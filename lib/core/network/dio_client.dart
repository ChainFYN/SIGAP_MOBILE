import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/auth_service.dart';
import '../constants/api_constants.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();
  late final Dio dio;
  bool _isHandlingUnauthorized = false;

  factory DioClient() => _instance;

  DioClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Interceptor untuk menyisipkan Bearer Token otomatis
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          // Tangani jika terjadi error 401 (Unauthenticated) pada endpoint terproteksi
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.endsWith('/login') ||
              path.endsWith('/register') ||
              path.endsWith('/logout');

          if (error.response?.statusCode == 401 &&
              !isAuthEndpoint &&
              !_isHandlingUnauthorized) {
            final hadToken = await AuthService.isLoggedIn();
            if (hadToken) {
              _isHandlingUnauthorized = true;
              try {
                await AuthService.clearLocalSession();
                AuthService.onUnauthorized?.call();
              } finally {
                _isHandlingUnauthorized = false;
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }
}
