import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/socket_service.dart';
import '../models/order_model.dart';
import '../models/settings_model.dart';

class OrdersProvider extends ChangeNotifier {
  List<TableOrderGroup> _groups = [];
  List<PaymentTypeModel> _paymentTypes = [];
  String _currency = 'INR';
  bool _isLoading = false;
  String? _error;

  List<TableOrderGroup> get groups => _groups;
  List<PaymentTypeModel> get paymentTypes => _paymentTypes;
  String get currency => _currency;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> initAndFetch() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiClient.instance.dio.get('/orders/init'),
        ApiClient.instance.dio.get('/orders'),
      ]);

      final initData = results[0].data;
      if (initData is Map<String, dynamic>) {
        _paymentTypes = ((initData['paymentTypes'] as List?) ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PaymentTypeModel.fromJson)
            .toList();
        final store = initData['storeSettings'];
        if (store is Map && store['currency'] != null) {
          _currency = store['currency'].toString();
        }
      }

      final ordersData = results[1].data;
      if (ordersData is List) {
        _groups = ordersData
            .whereType<Map<String, dynamic>>()
            .map(TableOrderGroup.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to load orders.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshOrders() async {
    try {
      final res = await ApiClient.instance.dio.get('/orders');
      if (res.data is List) {
        _groups = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(TableOrderGroup.fromJson)
            .toList();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> updateOrderItemStatus(int itemId, String status) async {
    try {
      await ApiClient.instance.dio.post(
        '/orders/update-status/$itemId',
        data: {'status': status},
      );
      SocketService.instance.emitOrderUpdate();
      await refreshOrders();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrders(List<int> orderIds) async {
    try {
      await ApiClient.instance.dio.post(
        '/orders/cancel',
        data: {'orderIds': orderIds},
      );
      SocketService.instance.emitOrderUpdate();
      await refreshOrders();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> completeOrders(List<int> orderIds) async {
    try {
      await ApiClient.instance.dio.post(
        '/orders/complete',
        data: {'orderIds': orderIds},
      );
      SocketService.instance.emitOrderUpdate();
      await refreshOrders();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<OrderPaymentSummary?> getPaymentSummary(List<int> orderIds) async {
    try {
      final res = await ApiClient.instance.dio.post(
        '/orders/complete-order-payment-summary',
        data: {'orderIds': orderIds},
      );
      if (res.data is Map<String, dynamic>) {
        return OrderPaymentSummary.fromJson(
          res.data as Map<String, dynamic>,
        );
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
    }
    return null;
  }

  Future<bool> payAndCompleteOrders({
    required List<int> orderIds,
    required double subTotal,
    required double taxTotal,
    required double serviceChargeTotal,
    required double total,
    required int selectedPaymentType,
  }) async {
    try {
      await ApiClient.instance.dio.post(
        '/orders/complete-and-pay-order',
        data: {
          'orderIds': orderIds,
          'subTotal': subTotal,
          'taxTotal': taxTotal,
          'serviceChargeTotal': serviceChargeTotal,
          'total': total,
          'selectedPaymentType': selectedPaymentType,
        },
      );
      SocketService.instance.emitOrderUpdate();
      await refreshOrders();
      return true;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
      notifyListeners();
      return false;
    }
  }
}
