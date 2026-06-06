import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../constants/api_constants.dart';

/// Automatically attaches Firebase ID token to every request.
class AuthInterceptor extends Interceptor {
  final FirebaseAuth _auth;

  AuthInterceptor(this._auth);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final token = await user.getIdToken();
        options.headers[ApiConstants.authorizationHeader] =
            '${ApiConstants.bearerPrefix}$token';
      }
    } catch (_) {
      // Silently continue even if token fetch fails
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // If 401, token might be expired — let the app handle sign-out
    handler.next(err);
  }
}
