import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/socket_service.dart';
import '../core/storage/local_storage.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  bool _subscriptionInactive = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _user != null;
  bool get subscriptionInactive => _subscriptionInactive;
  String? get error => _error;

  Future<void> initSession() async {
    await LocalStorage.init();
    await ApiClient.instance.init();

    ApiClient.instance.onUnauthorized = () {
      _forceLogoutLocal();
    };
    ApiClient.instance.onSubscriptionInactive = () {
      _subscriptionInactive = true;
      notifyListeners();
    };

    final userJson = LocalStorage.getUserJson();
    final token = LocalStorage.getAccessToken();

    if (userJson != null && token != null && token.isNotEmpty) {
      _user = UserModel.fromJson(userJson);
      _subscriptionInactive = !(_user!.isSubscriptionActive);
      SocketService.instance.connect(_user!.tenantId);
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> signIn(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.post(
        '/auth/signin',
        data: {
          'username': username.trim(),
          'password': password,
        },
      );

      if (res.statusCode == 200 && res.data is Map<String, dynamic>) {
        final data = res.data as Map<String, dynamic>;
        final token = data['accessToken']?.toString();
        final userMap = data['user'];

        if (token != null && token.isNotEmpty) {
          await LocalStorage.saveAccessToken(token);
        }
        if (userMap is Map<String, dynamic>) {
          await LocalStorage.saveUserJson(userMap);
          _user = UserModel.fromJson(userMap);
          _subscriptionInactive = !(_user!.isSubscriptionActive);
          SocketService.instance.connect(_user!.tenantId);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = 'Invalid credentials';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Unable to sign in. Please check your credentials.',
      );
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String bizName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.post(
        '/auth/signup',
        data: {
          'biz_name': bizName.trim(),
          'username': email.trim(),
          'password': password,
        },
      );

      _isLoading = false;
      notifyListeners();
      return res.statusCode == 200;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Unable to create account right now.',
      );
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await ApiClient.instance.dio.post('/auth/signout');
    } catch (_) {
      // Clear local session regardless of network failure
    }
    await _forceLogoutLocal();
  }

  Future<void> _forceLogoutLocal() async {
    SocketService.instance.disconnect();
    await ApiClient.instance.clearCookies();
    await LocalStorage.clearSession();
    _user = null;
    _subscriptionInactive = false;
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> fetchDevices() async {
    final res = await ApiClient.instance.dio.get('/auth/devices');
    if (res.data is List) {
      return (res.data as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  Future<void> removeDevice(dynamic deviceId) async {
    await ApiClient.instance.dio.post(
      '/auth/remove-device',
      data: {'device_id': deviceId},
    );
  }
}
