import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/socket_service.dart';
import '../models/order_model.dart';

class KitchenProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = 'all'; // all | created | preparing | completed

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  List<OrderModel> get filteredOrders {
    if (_statusFilter == 'all') return _orders;
    return _orders.where((o) {
      return o.items.any((i) => i.status == _statusFilter);
    }).toList();
  }

  void setStatusFilter(String filter) {
    _statusFilter = filter;
    notifyListeners();
  }

  Future<void> fetchKitchenOrders({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }

    try {
      final res = await ApiClient.instance.dio.get('/kitchen');
      if (res.data is List) {
        _orders = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(OrderModel.fromJson)
            .toList();
      }
    } catch (e) {
      if (!silent) {
        _error = ApiClient.extractErrorMessage(
          e,
          fallback: 'Failed to load kitchen orders.',
        );
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateItemStatus(int itemId, String status) async {
    try {
      await ApiClient.instance.dio.post(
        '/kitchen/$itemId',
        data: {'status': status},
      );
      SocketService.instance.emitOrderUpdate();
      await fetchKitchenOrders(silent: true);
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
