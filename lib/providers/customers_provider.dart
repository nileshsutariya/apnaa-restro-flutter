import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/customer_model.dart';

class CustomersProvider extends ChangeNotifier {
  List<CustomerModel> _customers = [];
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCustomers = 0;
  bool _isLoading = false;
  String? _error;
  String _filter = '';

  List<CustomerModel> get customers => _customers;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalCustomers => _totalCustomers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustomers({int page = 1, String? filter}) async {
    _currentPage = page;
    if (filter != null) _filter = filter;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/customers',
        queryParameters: {
          'page': page,
          'perPage': 20,
          if (_filter.trim().isNotEmpty) 'filter': _filter.trim(),
        },
      );
      if (res.data is Map<String, dynamic>) {
        final data = res.data as Map<String, dynamic>;
        _customers = ((data['customers'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map(CustomerModel.fromJson)
            .toList();
        _totalPages = int.tryParse(data['totalPages']?.toString() ?? '1') ?? 1;
        _totalCustomers =
            int.tryParse(data['totalCustomers']?.toString() ?? '0') ??
                _customers.length;
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load customers.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<CustomerModel>> searchCustomers(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final res = await ApiClient.instance.dio.get(
        '/customers/search-by-phone-name/search',
        queryParameters: {'q': query.trim()},
      );
      if (res.data is List) {
        return (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(CustomerModel.fromJson)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<bool> addCustomer({
    required String phone,
    required String name,
    String? email,
    String? birthDate,
    String? gender,
    bool isMember = false,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/customers/add',
        data: {
          'phone': phone.trim(),
          'name': name.trim(),
          'email': email?.trim().isEmpty == true ? null : email?.trim(),
          'birthDate': birthDate?.isEmpty == true ? null : birthDate,
          'gender': gender?.isEmpty == true ? null : gender,
          'isMember': isMember ? 1 : 0,
        },
      );
      await fetchCustomers(page: 1, filter: _filter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCustomer({
    required String phone,
    required String name,
    String? email,
    String? birthDate,
    String? gender,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/customers/$phone/update',
        data: {
          'name': name.trim(),
          'email': email?.trim().isEmpty == true ? null : email?.trim(),
          'birthDate': birthDate?.isEmpty == true ? null : birthDate,
          'gender': gender?.isEmpty == true ? null : gender,
        },
      );
      await fetchCustomers(page: _currentPage, filter: _filter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCustomer(String phone) async {
    try {
      await ApiClient.instance.dio.delete('/customers/$phone/delete');
      await fetchCustomers(page: _currentPage, filter: _filter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
