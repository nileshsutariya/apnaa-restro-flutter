import 'dart:async';
import 'dart:io';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../config/app_config.dart';
import '../storage/local_storage.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;
  CookieJar? _cookieJar;
  bool _initialized = false;
  Completer<bool>? _refreshCompleter;

  VoidCallback? onUnauthorized;
  VoidCallback? onSubscriptionInactive;

  Dio get dio => _dio;

  Future<void> init() async {
    if (_initialized) return;

    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 25),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    if (!kIsWeb) {
      try {
        final Directory dir = await getApplicationDocumentsDirectory();
        _cookieJar = PersistCookieJar(
          ignoreExpires: true,
          storage: FileStorage('${dir.path}/.cookies/'),
        );
      } catch (_) {
        _cookieJar = CookieJar();
      }
      _dio.interceptors.add(CookieManager(_cookieJar!));
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = LocalStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final lang = LocalStorage.getLanguage();
          if (lang.isNotEmpty && !options.queryParameters.containsKey('lang')) {
            options.queryParameters['lang'] = lang;
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final requestOptions = error.requestOptions;

          if (status == 402) {
            onSubscriptionInactive?.call();
            return handler.next(error);
          }

          final isAuthEndpoint = requestOptions.path.contains('/auth/signin') ||
              requestOptions.path.contains('/auth/signup') ||
              requestOptions.path.contains('/auth/refresh-token');

          if (status == 401 &&
              !isAuthEndpoint &&
              requestOptions.extra['_retry'] != true) {
            requestOptions.extra['_retry'] = true;

            bool refreshed = false;
            if (_refreshCompleter != null) {
              refreshed = await _refreshCompleter!.future;
            } else {
              _refreshCompleter = Completer<bool>();
              try {
                final refreshRes = await _dio.post('/auth/refresh-token');
                if (refreshRes.statusCode == 200) {
                  final newToken = refreshRes.data?['newAccessToken'] as String?;
                  if (newToken != null && newToken.isNotEmpty) {
                    await LocalStorage.saveAccessToken(newToken);
                  }
                  final userDetails = refreshRes.data?['userDetails'];
                  if (userDetails is Map<String, dynamic>) {
                    await LocalStorage.saveUserJson(userDetails);
                  }
                  refreshed = true;
                }
              } catch (_) {
                refreshed = false;
              } finally {
                _refreshCompleter?.complete(refreshed);
                _refreshCompleter = null;
              }
            }

            if (refreshed) {
              final latestToken = LocalStorage.getAccessToken();
              if (latestToken != null && latestToken.isNotEmpty) {
                requestOptions.headers['Authorization'] = 'Bearer $latestToken';
              }
              final retryResponse = await _dio.fetch(requestOptions);
              return handler.resolve(retryResponse);
            }

            await clearCookies();
            await LocalStorage.clearSession();
            onUnauthorized?.call();
          }

          handler.next(error);
        },
      ),
    );

    _initialized = true;
  }

  Future<void> clearCookies() async {
    try {
      await _cookieJar?.deleteAll();
    } catch (_) {}
  }

  static String extractErrorMessage(dynamic error, {String fallback = 'Something went wrong. Please try again.'}) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Unable to reach server. Please check your internet connection.';
      }
    }
    return fallback;
  }
}
