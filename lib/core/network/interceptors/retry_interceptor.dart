import 'dart:async';
import 'package:dio/dio.dart';

/// Automatically retries failed requests up to [retries] times.
class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int retries;
  final List<int> retryStatusCodes;
  final Duration retryDelay;

  RetryInterceptor({
    required this.dio,
    this.retries = 3,
    this.retryStatusCodes = const [500, 502, 503, 504],
    this.retryDelay = const Duration(milliseconds: 500),
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retriesLeft = (extra['retriesLeft'] as int?) ?? retries;

    final shouldRetry = retriesLeft > 0 &&
        (err.type == DioExceptionType.connectionError ||
            err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            (err.response != null &&
                retryStatusCodes.contains(err.response!.statusCode)));

    if (shouldRetry) {
      await Future.delayed(retryDelay * (retries - retriesLeft + 1));

      err.requestOptions.extra['retriesLeft'] = retriesLeft - 1;

      try {
        final response = await dio.request<dynamic>(
          err.requestOptions.path,
          data: err.requestOptions.data,
          queryParameters: err.requestOptions.queryParameters,
          options: Options(
            method: err.requestOptions.method,
            headers: err.requestOptions.headers,
            extra: err.requestOptions.extra,
          ),
        );
        handler.resolve(response);
        return;
      } on DioException catch (e) {
        handler.next(e);
        return;
      }
    }

    handler.next(err);
  }
}
