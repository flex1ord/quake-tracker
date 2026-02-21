import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/error/exceptions.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/core/error/failure_mapper.dart';

void main() {
  group('mapExceptionToFailure переводит исключения data-слоя в Failure', () {
    test('NetworkException -> NetworkFailure, текст пробрасывается', () {
      final failure = mapExceptionToFailure(
        const NetworkException('Wi-Fi отвалился'),
      );

      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'Wi-Fi отвалился');
    });

    test('ServerException -> ServerFailure, текст пробрасывается', () {
      final failure = mapExceptionToFailure(
        const ServerException('USGS отдал 503', statusCode: 503),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.message, 'USGS отдал 503');
    });

    test('ParseException -> ParseFailure, текст пробрасывается', () {
      final failure = mapExceptionToFailure(
        const ParseException('кривой GeoJSON'),
      );

      expect(failure, isA<ParseFailure>());
      expect(failure.message, 'кривой GeoJSON');
    });

    test('CacheException -> CacheFailure, текст пробрасывается', () {
      final failure = mapExceptionToFailure(
        const CacheException('база заблокирована'),
      );

      expect(failure, isA<CacheFailure>());
      expect(failure.message, 'база заблокирована');
    });
  });

  group('уже готовый Failure', () {
    test(
      'возвращается тем же объектом, а не заворачивается в UnknownFailure',
      () {
        const original = CacheFailure('Локальная база недоступна');

        final mapped = mapExceptionToFailure(original);

        expect(identical(mapped, original), isTrue);
        expect(mapped, isA<CacheFailure>());
        expect(mapped, isNot(isA<UnknownFailure>()));
      },
    );

    test('сохраняет конкретный подтип и своё сообщение', () {
      const original = ServerFailure('пятисотка');

      final mapped = mapExceptionToFailure(original);

      expect(mapped, isA<ServerFailure>());
      expect(mapped.message, 'пятисотка');
      expect(identical(mapped, original), isTrue);
    });
  });

  test('неизвестный объект -> UnknownFailure с текстом ошибки', () {
    final failure = mapExceptionToFailure(ArgumentError('совсем не то'));

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, contains('совсем не то'));
  });

  test('обычный String тоже становится UnknownFailure', () {
    final failure = mapExceptionToFailure('что-то пошло не так');

    expect(failure, isA<UnknownFailure>());
    expect(failure.message, 'что-то пошло не так');
  });
}
