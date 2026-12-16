import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/inventory_model.dart';

class InventoryProvider extends ChangeNotifier {
  List<InventoryItemModel> _items = [];
  List<InventoryLogModel> _logs = [];
  InventoryStatusCounts _counts = const InventoryStatusCounts();
  String _statusFilter = 'all'; // all | in | low | out
  bool _isLoading = false;
  String? _error;

  List<InventoryItemModel> get items => _items;
  List<InventoryLogModel> get logs => _logs;
  InventoryStatusCounts get counts => _counts;
  String get statusFilter => _statusFilter;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchItems({String status = 'all'}) async {
    _statusFilter = status;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/inventory',
        queryParameters: {'status': status},
      );
      if (res.data is Map<String, dynamic>) {
        final data = res.data as Map<String, dynamic>;
        _items = ((data['items'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map(InventoryItemModel.fromJson)
            .toList();
        if (data['statusCounts'] is Map<String, dynamic>) {
          _counts = InventoryStatusCounts.fromJson(
            data['statusCounts'] as Map<String, dynamic>,
          );
        }
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load inventory.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchLogs({String type = 'last_7days', String? movementType}) async {
    try {
      final res = await ApiClient.instance.dio.get(
        '/inventory/logs',
        queryParameters: {
          'type': type,
          if (movementType != null && movementType.isNotEmpty)
            'movementType': movementType,
        },
      );
      if (res.data is List) {
        _logs = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(InventoryLogModel.fromJson)
            .toList();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> addItem({
    required String title,
    required double quantity,
    required String unit,
    required double minThreshold,
    required int expireDays,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/inventory/add-item',
        data: {
          'title': title.trim(),
          'quantity': quantity,
          'unit': unit.trim(),
          'min_quantity_threshold': minThreshold,
          'expireDays': expireDays,
        },
      );
      await fetchItems(status: _statusFilter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> addStockMovement({
    required int itemId,
    required String movementType, // IN | OUT | WASTAGE
    required double quantity,
    String? note,
  }) async {
    try {
      await ApiClient.instance.dio.patch(
        '/inventory/$itemId/add-stock-movement',
        data: {
          'movementType': movementType,
          'quantity': quantity,
          'note': note?.trim(),
        },
      );
      await fetchItems(status: _statusFilter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteItem(int id) async {
    try {
      await ApiClient.instance.dio.delete('/inventory/$id');
      await fetchItems(status: _statusFilter);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
