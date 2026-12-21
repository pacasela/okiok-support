import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Error surfaced by [ApiClient] with a human-readable Russian message.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.details});

  final String message;
  final int? statusCode;
  final Object? details;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  @override
  String toString() => message;
}

String _fallbackMessage(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Сервер не отвечает. Проверьте соединение и повторите';
    case DioExceptionType.connectionError:
      return 'Нет соединения с сервером';
    case DioExceptionType.badCertificate:
      return 'Не удалось проверить сертификат сервера';
    case DioExceptionType.cancel:
      return 'Запрос отменён';
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 401) return 'Сессия истекла. Войдите снова';
      if (code == 403) return 'Недостаточно прав';
      if (code == 404) return 'Не найдено';
      if (code == 429) return 'Слишком много запросов. Подождите немного';
      if (code != null && code >= 500) return 'Ошибка сервера. Попробуйте позже';
      return 'Ошибка запроса';
    default:
      return 'Неизвестная ошибка сети';
  }
}

/// Thin Dio wrapper: JSON in / JSON out, bearer token, unified errors.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.token,
    Dio? dio,
  })  : dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl.replaceAll(RegExp(r'/+$'), ''),
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 25),
                sendTimeout: const Duration(seconds: 30),
                headers: const {'Accept': 'application/json'},
                // We validate status ourselves so error bodies stay readable.
                validateStatus: (code) => code != null && code < 500,
              ),
            ) {
    this.dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final value = token();
              if (value != null && value.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $value';
              }
              handler.next(options);
            },
            onResponse: (response, handler) {
              final code = response.statusCode ?? 0;
              if (code == 401) onUnauthorized?.call();
              if (code >= 400) {
                handler.reject(
                  DioException(
                    requestOptions: response.requestOptions,
                    response: response,
                    type: DioExceptionType.badResponse,
                  ),
                );
                return;
              }
              handler.next(response);
            },
            onError: (error, handler) {
              if (error.response?.statusCode == 401) onUnauthorized?.call();
              handler.next(error);
            },
          ),
        );
  }

  final Dio dio;
  final String? Function() token;

  /// Called once when the server rejects the session (401).
  void Function()? onUnauthorized;

  String get baseUrl => dio.options.baseUrl;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) =>
      _request(() => dio.get<dynamic>(path, queryParameters: _clean(query)));

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
  }) =>
      _request(() => dio.post<dynamic>(path, data: data, queryParameters: _clean(query)));

  Future<Map<String, dynamic>> patch(
    String path, {
    Object? data,
  }) =>
      _request(() => dio.patch<dynamic>(path, data: data));

  Future<Map<String, dynamic>> put(
    String path, {
    Object? data,
  }) =>
      _request(() => dio.put<dynamic>(path, data: data));

  Future<Map<String, dynamic>> delete(String path, {Object? data}) =>
      _request(() => dio.delete<dynamic>(path, data: data));

  /// Raw bytes (private attachments, images).
  Future<Uint8List> getBytes(String path) async {
    try {
      final response = await dio.get<List<int>>(
        path,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (e) {
      final body = e.response?.data;
      throw ApiException(
        body is Map ? (body['error']?.toString() ?? _fallbackMessage(e)) : _fallbackMessage(e),
        statusCode: e.response?.statusCode,
      );
    }
  }

  /// Multipart upload (chat attachments, internal notes, ticket media).
  Future<Map<String, dynamic>> upload(
    String path, {
    Map<String, String> fields = const {},
    String? filePath,
    String fileField = 'file',
    String? fileName,
    String? mimeType,
  }) async {
    final form = FormData();
    fields.forEach((key, value) => form.fields.add(MapEntry(key, value)));
    if (filePath != null) {
      form.files.add(
        MapEntry(
          fileField,
          await MultipartFile.fromFile(
            filePath,
            filename: fileName ?? filePath.split(RegExp(r'[\\/]')).last,
            contentType: mimeType == null ? null : DioMediaType.parse(mimeType),
          ),
        ),
      );
    }
    return _request(() => dio.post<dynamic>(path, data: form));
  }

  Future<Map<String, dynamic>> _request(Future<Response<dynamic>> Function() run) async {
    try {
      final response = await run();
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
      return {'data': data};
    } on DioException catch (e) {
      final body = e.response?.data;
      String? serverMessage;
      if (body is Map) {
        serverMessage = (body['error'] ?? body['message'])?.toString();
      }
      throw ApiException(
        serverMessage ?? _fallbackMessage(e),
        statusCode: e.response?.statusCode,
        details: body,
      );
    }
  }

  Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    final result = <String, dynamic>{};
    query.forEach((key, value) {
      if (value == null) return;
      if (value is String && value.isEmpty) return;
      result[key] = value;
    });
    return result.isEmpty ? null : result;
  }
}
