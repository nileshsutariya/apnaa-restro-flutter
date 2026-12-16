import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/reservation_model.dart';
import '../models/settings_model.dart';

class ReservationsProvider extends ChangeNotifier {
  List<ReservationModel> _reservations = [];
  List<StoreTableModel> _tables = [];
  bool _isLoading = false;
  String? _error;
  String _filterType = 'today'; // today | tomorrow | yesterday | this_month | custom

  List<ReservationModel> get reservations => _reservations;
  List<StoreTableModel> get tables => _tables;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterType => _filterType;

  Future<void> initAndFetch({String type = 'today', String? from, String? to}) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiClient.instance.dio.get('/reservations/init'),
        ApiClient.instance.dio.get(
          '/reservations',
          queryParameters: {
            'type': type,
            if (from != null) 'from': from,
            if (to != null) 'to': to,
          },
        ),
      ]);

      final initData = results[0].data;
      if (initData is Map && initData['storeTables'] is List) {
        _tables = (initData['storeTables'] as List)
            .whereType<Map<String, dynamic>>()
            .map(StoreTableModel.fromJson)
            .toList();
      }

      if (results[1].data is List) {
        _reservations = (results[1].data as List)
            .whereType<Map<String, dynamic>>()
            .map(ReservationModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load reservations.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReservations({required String type, String? from, String? to}) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/reservations',
        queryParameters: {
          'type': type,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );
      if (res.data is List) {
        _reservations = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(ReservationModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load reservations.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchReservations(String query) async {
    if (query.trim().isEmpty) {
      return fetchReservations(type: _filterType);
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/reservations/search',
        queryParameters: {'q': query.trim()},
      );
      if (res.data is List) {
        _reservations = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(ReservationModel.fromJson)
            .toList();
      }
    } catch (e) {
      _reservations = [];
      _error = ApiClient.extractErrorMessage(e, fallback: 'No reservations found.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addReservation({
    required String customerId,
    required String date,
    int? tableId,
    required String status,
    String? notes,
    required int peopleCount,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/reservations/add',
        data: {
          'customerId': customerId,
          'date': date,
          'tableId': tableId,
          'status': status,
          'notes': notes,
          'peopleCount': peopleCount,
        },
      );
      await fetchReservations(type: _filterType);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateReservation({
    required int id,
    required String date,
    int? tableId,
    required String status,
    String? notes,
    required int peopleCount,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/reservations/update/$id',
        data: {
          'date': date,
          'tableId': tableId,
          'status': status,
          'notes': notes,
          'peopleCount': peopleCount,
        },
      );
      await fetchReservations(type: _filterType);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelReservation(int id) async {
    try {
      await ApiClient.instance.dio.post('/reservations/cancel/$id');
      await fetchReservations(type: _filterType);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReservation(int id) async {
    try {
      await ApiClient.instance.dio.delete('/reservations/delete/$id');
      await fetchReservations(type: _filterType);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
