import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

/// Configured Dio HTTP client for LinguaFlow backend communication.
class DioClient {
  static Dio? _instance;

  static Dio getInstance({required AuthInterceptor authInterceptor}) {
    _instance ??= _createDio(authInterceptor);
    return _instance!;
  }

  static Dio _createDio(AuthInterceptor authInterceptor) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.backendBaseUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        sendTimeout: const Duration(milliseconds: AppConstants.sendTimeout),
        headers: {
          'Content-Type': ApiConstants.contentTypeJson,
          'Accept': ApiConstants.contentTypeJson,
        },
        responseType: ResponseType.json,
      ),
    );

    // Add interceptors in order
    dio.interceptors.addAll([
      authInterceptor,
      RetryInterceptor(dio: dio, retries: AppConstants.maxRetries),
      LoggingInterceptor(logger: Logger()),
    ]);

    return dio;
  }

  // Prevent instantiation
  DioClient._();
}
