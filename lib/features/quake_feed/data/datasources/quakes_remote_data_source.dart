import 'dart:isolate';

import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/usgs_endpoints.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';
import '../models/quake_geo_json_parser.dart';

/// Сеть для ленты землетрясений: USGS отдаёт GeoJSON без ключа.
abstract interface class QuakesRemoteDataSource {
  /// Сводка за период — готовый фид USGS, без query-параметров.
  Future<List<QuakeEarthquake>> fetchFeed(QuakePeriod period);

  /// Одно событие по id из detail-эндпоинта.
  Future<QuakeEarthquake> fetchById(String id);
}

/// Реализация поверх [DioClient].
///
/// Наружу отдаём только доменные сущности: исключения data-слоя здесь же
/// приводятся к [NetworkException] / [ServerException] / [ParseException].
/// Тяжёлый разбор GeoJSON уезжает в отдельный изолят — UI-изолят не должен
/// дёргаться на фиде месяца.
class UsgsQuakesRemoteDataSource implements QuakesRemoteDataSource {
  UsgsQuakesRemoteDataSource(this._client);

  final DioClient _client;

  @override
  Future<List<QuakeEarthquake>> fetchFeed(QuakePeriod period) async {
    final raw = await _download(_endpointFor(period));
    return _parseFeedIsolated(raw);
  }

  @override
  Future<QuakeEarthquake> fetchById(String id) async {
    final trimmed = id.trim();
    if (trimmed.isEmpty) {
      throw const ParseException('Пустой идентификатор события');
    }

    final quake = await _parseFeatureIsolated(
      await _download(UsgsEndpoints.detail(trimmed)),
    );
    if (quake == null) {
      throw ParseException('USGS не вернул событие $trimmed');
    }

    return quake;
  }

  /// Период -> адрес готовой сводки.
  String _endpointFor(QuakePeriod period) {
    return switch (period) {
      QuakePeriod.hour => UsgsEndpoints.summaryHour,
      QuakePeriod.day => UsgsEndpoints.summaryDay,
      QuakePeriod.week => UsgsEndpoints.summaryWeek,
      QuakePeriod.month => UsgsEndpoints.summaryMonth,
    };
  }

  /// Единственное место, где мы видим DioException, — сразу и переводим.
  Future<String> _download(String path) async {
    try {
      return await _client.getRaw(path);
    } on DioException catch (error) {
      throw _mapDioException(error);
    }
  }

  Future<List<QuakeEarthquake>> _parseFeedIsolated(String raw) async {
    try {
      return await Isolate.run(() => parseQuakeFeatureCollection(raw));
    } on ParseException {
      rethrow;
    } catch (error) {
      throw ParseException('Не удалось разобрать фид USGS: $error');
    }
  }

  Future<QuakeEarthquake?> _parseFeatureIsolated(String raw) async {
    try {
      return await Isolate.run(() => parseQuakeFeature(raw));
    } on ParseException {
      rethrow;
    } catch (error) {
      throw ParseException('Не удалось разобрать событие из USGS: $error');
    }
  }
}

/// Перевод [DioException] в исключение data-слоя.
///
/// Таймауты и обрыв связи — сеть; ответ пришёл, но плохой — сервер.
/// `unknown` без ответа трактуем как сеть, с ответом — как сервер.
Exception _mapDioException(DioException error) {
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    // Тело пришло, но не успело преобразоваться, — тот же таймаут по сути.
    DioExceptionType.transformTimeout => const NetworkException(
      'USGS не ответил за отведённое время',
    ),
    DioExceptionType.connectionError => const NetworkException(
      'Нет соединения с USGS',
    ),
    DioExceptionType.cancel => const ServerException('Запрос к USGS отменён'),
    DioExceptionType.badCertificate => const ServerException(
      'Не удалось проверить сертификат USGS',
    ),
    // Пустое тело DioClient.getRaw сам превращает в badResponse, поэтому
    // пустой ответ стабильно приходит сюда, а не в парсер.
    DioExceptionType.badResponse => ServerException(
      'USGS ответил ошибкой ${error.response?.statusCode ?? 'без кода'}',
      statusCode: error.response?.statusCode,
    ),
    DioExceptionType.unknown =>
      error.response == null
          ? NetworkException(
              'Не удалось связаться с USGS: ${error.message ?? 'неизвестно'}',
            )
          : ServerException(
              'USGS ответил ошибкой ${error.response?.statusCode ?? 'без кода'}',
              statusCode: error.response?.statusCode,
            ),
  };
}
