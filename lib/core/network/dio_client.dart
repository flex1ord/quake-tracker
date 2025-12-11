import 'package:dio/dio.dart';

import 'usgs_endpoints.dart';

/// Единственное место, где мы знаем про Dio.
///
/// Клиент создаётся заново на каждый изолят (UI, FCM, workmanager) —
/// инстансы между изолятами не передаём, это запрещено правилами проекта.
class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? _create();

  final Dio _dio;

  Dio get dio => _dio;

  static Dio _create() {
    return Dio(
      BaseOptions(
        baseUrl: UsgsEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        responseType: ResponseType.plain,
        headers: const {'Accept': 'application/json'},
      ),
    );
  }

  /// Тянем фид как строку: парсинг всё равно уедет в отдельный изолят,
  /// поэтому отдавать сюда Map нет смысла.
  Future<String> getRaw(String path) async {
    final response = await _dio.get<String>(path);
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 0,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    return data;
  }
}
