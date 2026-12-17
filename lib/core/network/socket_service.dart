import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../storage/local_storage.dart';

class SocketService {
  SocketService._();

  static final SocketService instance = SocketService._();

  io.Socket? _socket;
  int? _tenantId;
  bool _isConnected = false;

  bool get isConnected => _isConnected;

  final List<VoidCallback> _newOrderListeners = [];
  final List<VoidCallback> _orderUpdateListeners = [];

  void connect(int? tenantId) {
    if (tenantId == null) return;
    _tenantId = tenantId;

    if (_socket != null) {
      if (_socket!.connected) {
        _socket!.emit('authenticate', tenantId);
      } else {
        _socket!.connect();
      }
      return;
    }

    final parsedUri = Uri.tryParse(AppConfig.socketUrl);
    final origin = parsedUri != null
        ? '${parsedUri.scheme}://${parsedUri.authority}'
        : AppConfig.socketUrl;
    final basePath = (parsedUri?.path ?? '').replaceAll(RegExp(r'/+$'), '');
    final socketPath = '$basePath/socket.io/';
    final token = LocalStorage.getAccessToken();

    final builder = io.OptionBuilder()
        .setTransports(['websocket', 'polling'])
        .setPath(socketPath)
        .enableAutoConnect()
        .enableReconnection();

    if (token != null && token.isNotEmpty) {
      builder.setAuth({'token': token});
    }

    _socket = io.io(origin, builder.build());

    _socket!.onConnect((_) {
      _isConnected = true;
      if (_tenantId != null) {
        _socket!.emit('authenticate', _tenantId);
      }
    });

    _socket!.onDisconnect((_) {
      _isConnected = false;
    });

    _socket!.on('new_order', (_) {
      for (final cb in List<VoidCallback>.from(_newOrderListeners)) {
        cb();
      }
    });

    _socket!.on('order_update', (_) {
      for (final cb in List<VoidCallback>.from(_orderUpdateListeners)) {
        cb();
      }
    });
  }

  void emitNewOrder({
    required dynamic tokenNo,
    required dynamic orderId,
    required int tenantId,
  }) {
    if (_socket != null) {
      _socket!.emit('new_order_backend', [
        {'tokenNo': tokenNo, 'orderId': orderId},
        tenantId,
      ]);
    }
  }

  void emitOrderUpdate() {
    if (_socket != null && _tenantId != null) {
      _socket!.emit('order_update_backend', [{}, _tenantId]);
    }
  }

  void addNewOrderListener(VoidCallback cb) {
    if (!_newOrderListeners.contains(cb)) {
      _newOrderListeners.add(cb);
    }
  }

  void removeNewOrderListener(VoidCallback cb) {
    _newOrderListeners.remove(cb);
  }

  void addOrderUpdateListener(VoidCallback cb) {
    if (!_orderUpdateListeners.contains(cb)) {
      _orderUpdateListeners.add(cb);
    }
  }

  void removeOrderUpdateListener(VoidCallback cb) {
    _orderUpdateListeners.remove(cb);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
    _tenantId = null;
  }
}
