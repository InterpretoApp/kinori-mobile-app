import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_kinori/core/constants/api_error_constants.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/core/utils/logger.dart';

import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/toast_view.dart';

final apiService = _ApiService();

class _ApiService {
  static final _ApiService _instance = _ApiService._internal();
  factory _ApiService() => _instance;

  static final Dio _dio = _createDio();

  _ApiService._internal();

  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    dio.interceptors.add(ApiInterceptor());
    return dio;
  }

  Future<Response> post({
    required String url,
    required Map<String, dynamic> body,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    logger.i('POST Request - URL: $url, Body: $body');
    try {
      final response = await _dio.post(
        url,
        data: FormData.fromMap(body),
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      logger.e('POST Error: $e');
      rethrow;
    }
  }

  Future<Response> put({
    required String url,
    required Map<String, dynamic> body,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    logger.i('PUT Request - URL: $url, Body: $body');
    try {
      final response = await _dio.put(
        url,
        data: FormData.fromMap(body),
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      logger.e('PUT Error: $e');
      rethrow;
    }
  }

  Future<Response> get({
    required String url,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    logger.i('GET Request - URL: $url, Query: $queryParameters');
    try {
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      logger.e('GET Error: $e');
      rethrow;
    }
  }

  Future<Response> delete({
    required String url,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? body,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    logger.i('DELETE Request - URL: $url, Query: $queryParameters, Body: $body');
    try {
      final response = await _dio.delete(
        url,
        queryParameters: queryParameters,
        data: body,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      logger.e('DELETE Error: $e');
      rethrow;
    }
  }

  Future<Response> uploadFile({
    required String url,
    required File file,
    required String fileName,
    Map<String, dynamic>? additionalData,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        ...?additionalData,
      });

      final response = await _dio.post(
        url,
        data: formData,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      logger.e('File Upload Error: $e');
      rethrow;
    }
  }

  void cancelRequests(CancelToken cancelToken) {
    cancelToken.cancel('Request cancelled');
  }
}

class ApiInterceptor extends Interceptor {
  static bool _isLoggingOut = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      final userModel = app.userModel.value;
      if (userModel != null) {
        logger.i('Adding auth headers: apikey=${userModel.userAuth?.apikey} token=${userModel.userAuth?.token}');
        options.headers.addAll({
          'apikey': userModel.userAuth?.apikey,
          'token': userModel.userAuth?.token,
        });
      }
      return handler.next(options);
    } catch (e) {
      logger.e('Request Interceptor Error: $e');
      return handler.next(options);
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    String responseData;
    if (response.data is ResponseBody) {
      responseData = 'Stream response';
    } else {
      try {
        responseData = jsonEncode(response.data);
      } catch (e) {
        responseData = 'Non-encodable response: ${response.data.runtimeType}';
      }
    }

    logger.i(
      '${response.requestOptions.method} Success - '
          'URL: ${response.requestOptions.path}, '
          'Body: ${response.requestOptions.data}, '
          'Query: ${response.requestOptions.queryParameters}, '
          'Response: $responseData',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    DioException error = err;

    if (err.error is SocketException) {
      error = NoInternetConnectionException(err.requestOptions);
      return handler.next(error);
    }

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        error = ConnectionTimeOutException(err.requestOptions);
        break;
      case DioExceptionType.sendTimeout:
        error = SendTimeOutException(err.requestOptions);
        break;
      case DioExceptionType.receiveTimeout:
        error = ReceiveTimeOutException(err.requestOptions);
        break;
      case DioExceptionType.badResponse:
        switch (err.response?.statusCode) {
          case 400:
            error = BadRequestException(err.requestOptions);
            break;
          case 401:
          case 403:
            error = UnauthorizedException(err.requestOptions);
            logger.e('Unauthorized! Status Code: ${err.response?.statusCode}');
            _handleUnauthorizedError();
            break;
          case 404:
            error = NotFoundException(err.requestOptions);
            break;
          case 409:
            error = ConflictException(err.requestOptions);
            break;
          case 500:
            error = InternalServerErrorException(err.requestOptions);
            break;
        }
        break;
      case DioExceptionType.cancel:
        error = CancelledRequestException(err.requestOptions);
        break;
      default:
        error = UnknownException(err.requestOptions);
        break;
    }
    logger.e('API Error: ${error.message}');
    handler.next(error);
  }

  /// Handles unauthorized error and performs logout
  void _handleUnauthorizedError() {
    // Prevent multiple simultaneous logout calls
    if (_isLoggingOut) {
      logger.w('Logout already in progress, skipping duplicate logout');
      return;
    }

    _isLoggingOut = true;

    // Use Future.microtask to ensure this runs after the current event loop
    Future.microtask(() async {
      try {
        logger.i('Logout already in progress, skipping duplicate logout');

        // Perform logout
        await app.logout(isBlocked: true);

        logger.i('Forced logout completed successfully');
      } catch (e, stackTrace) {
        logger.e('Error during forced logout: $e', stackTrace);
      } finally {
        // Reset the flag after a short delay to allow for retry if needed
        Future.delayed(const Duration(seconds: 2), () {
          _isLoggingOut = false;
        });
      }
    });
  }
}