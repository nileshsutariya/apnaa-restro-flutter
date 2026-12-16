import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/menu_model.dart';
import '../models/settings_model.dart';

class SettingsProvider extends ChangeNotifier {
  StoreSettingsModel? _storeSettings;
  List<StoreTableModel> _tables = [];
  List<CategoryModel> _categories = [];
  List<PaymentTypeModel> _paymentTypes = [];
  List<TaxModel> _taxes = [];
  List<StaffUserModel> _users = [];
  double _serviceCharge = 0;

  bool _isLoading = false;
  String? _error;

  StoreSettingsModel? get storeSettings => _storeSettings;
  List<StoreTableModel> get tables => _tables;
  List<CategoryModel> get categories => _categories;
  List<PaymentTypeModel> get paymentTypes => _paymentTypes;
  List<TaxModel> get taxes => _taxes;
  List<StaffUserModel> get users => _users;
  double get serviceCharge => _serviceCharge;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchAllSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final responses = await Future.wait([
        ApiClient.instance.dio.get('/settings/store-setting'),
        ApiClient.instance.dio.get('/settings/store-tables'),
        ApiClient.instance.dio.get('/settings/categories'),
        ApiClient.instance.dio.get('/settings/payment-types'),
        ApiClient.instance.dio.get('/settings/taxes'),
        ApiClient.instance.dio.get('/settings/store-setting/service-charge'),
      ]);

      if (responses[0].data is Map<String, dynamic>) {
        _storeSettings = StoreSettingsModel.fromJson(
          responses[0].data as Map<String, dynamic>,
        );
      }
      if (responses[1].data is List) {
        _tables = (responses[1].data as List)
            .whereType<Map<String, dynamic>>()
            .map(StoreTableModel.fromJson)
            .toList();
      }
      if (responses[2].data is List) {
        _categories = (responses[2].data as List)
            .whereType<Map<String, dynamic>>()
            .map(CategoryModel.fromJson)
            .toList();
      }
      if (responses[3].data is List) {
        _paymentTypes = (responses[3].data as List)
            .whereType<Map<String, dynamic>>()
            .map(PaymentTypeModel.fromJson)
            .toList();
      }
      if (responses[4].data is List) {
        _taxes = (responses[4].data as List)
            .whereType<Map<String, dynamic>>()
            .map(TaxModel.fromJson)
            .toList();
      }
      _serviceCharge =
          double.tryParse(responses[5].data?.toString() ?? '0') ?? 0;

      try {
        final usersRes = await ApiClient.instance.dio.get('/users');
        if (usersRes.data is List) {
          _users = (usersRes.data as List)
              .whereType<Map<String, dynamic>>()
              .map(StaffUserModel.fromJson)
              .toList();
        }
      } catch (_) {
        _users = [];
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load settings.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveStoreDetails({
    required String storeName,
    required String address,
    required String phone,
    required String email,
    required String currency,
    required String timezone,
    required String resetTokenTime,
    required bool isQRMenuEnabled,
    required bool isQROrderEnabled,
    required bool isFeedbackEnabled,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/store-setting',
        data: {
          'storeName': storeName.trim(),
          'address': address.trim(),
          'phone': phone.trim(),
          'email': email.trim(),
          'currency': currency,
          'timezone': timezone,
          'resetTokenTime': resetTokenTime,
          'isQRMenuEnabled': isQRMenuEnabled,
          'isQROrderEnabled': isQROrderEnabled,
          'isFeedbackEnabled': isFeedbackEnabled,
        },
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateServiceCharge(double charge) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/store-setting/service-charge',
        data: {'serviceCharge': charge},
      );
      _serviceCharge = charge;
      notifyListeners();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Tables
  Future<bool> addTable(String title, String floor, int capacity) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/store-tables/add',
        data: {
          'title': title.trim(),
          'floor': floor.trim(),
          'seatingCapacity': capacity,
        },
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTable(int id) async {
    try {
      await ApiClient.instance.dio.delete('/settings/store-tables/$id');
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Categories
  Future<bool> addCategory(String title) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/categories/add',
        data: {'title': title.trim()},
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleCategoryVisibility(int id, bool isEnabled) async {
    try {
      await ApiClient.instance.dio.patch(
        '/settings/categories/change-visibility/$id',
        data: {'isEnabled': isEnabled ? 1 : 0},
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      await ApiClient.instance.dio.delete('/settings/categories/$id');
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Payment Types
  Future<bool> addPaymentType(String title, bool isActive) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/payment-types/add',
        data: {
          'title': title.trim(),
          'isActive': isActive ? 1 : 0,
        },
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> togglePaymentType(int id, bool isActive) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/payment-types/$id/toggle',
        data: {'isActive': isActive ? 1 : 0},
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePaymentType(int id) async {
    try {
      await ApiClient.instance.dio.delete('/settings/payment-types/$id');
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Taxes
  Future<bool> addTax(String title, double rate, String type) async {
    try {
      await ApiClient.instance.dio.post(
        '/settings/taxes/add',
        data: {'title': title.trim(), 'rate': rate, 'type': type},
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTax(int id) async {
    try {
      await ApiClient.instance.dio.delete('/settings/taxes/$id');
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // Staff Users
  Future<bool> addStaffUser({
    required String username,
    required String password,
    required String name,
    String? designation,
    String? phone,
    String? email,
    required List<String> scopes,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/users/add',
        data: {
          'username': username.trim(),
          'password': password,
          'name': name.trim(),
          'designation': designation?.trim(),
          'phone': phone?.trim(),
          'email': email?.trim(),
          'userScopes': scopes,
        },
      );
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStaffUser(String username) async {
    try {
      await ApiClient.instance.dio.delete('/users/delete/$username');
      await fetchAllSettings();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
