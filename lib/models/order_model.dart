import 'menu_model.dart';

double _toDouble(dynamic val) {
  if (val == null) return 0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0;
}

int _toInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? 0;
}

class OrderItemModel {
  final int id;
  final int orderId;
  final int itemId;
  final String itemTitle;
  final int? variantId;
  final String? variantTitle;
  final double price;
  final int quantity;
  final String status; // created | preparing | completed | cancelled
  final String? date;
  final String? notes;
  final List<AddonModel> addons;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.itemId,
    required this.itemTitle,
    this.variantId,
    this.variantTitle,
    required this.price,
    required this.quantity,
    required this.status,
    this.date,
    this.notes,
    this.addons = const [],
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final rawAddons = json['addons'];
    List<AddonModel> parsedAddons = [];
    if (rawAddons is List) {
      parsedAddons = rawAddons
          .whereType<Map<String, dynamic>>()
          .map(AddonModel.fromJson)
          .toList();
    }

    return OrderItemModel(
      id: _toInt(json['id']),
      orderId: _toInt(json['order_id']),
      itemId: _toInt(json['item_id']),
      itemTitle: (json['item_title'] ?? json['title'] ?? 'Item').toString(),
      variantId: json['variant_id'] != null ? _toInt(json['variant_id']) : null,
      variantTitle: json['variant_title']?.toString(),
      price: _toDouble(json['price']),
      quantity: _toInt(json['quantity']) == 0 ? 1 : _toInt(json['quantity']),
      status: (json['status'] ?? 'created').toString(),
      date: json['date']?.toString(),
      notes: json['notes']?.toString(),
      addons: parsedAddons,
    );
  }
}

class OrderModel {
  final int id;
  final String? date;
  final String deliveryType;
  final String customerType;
  final String? customerId;
  final String? customerName;
  final int? tableId;
  final String? tableTitle;
  final String? floor;
  final String status;
  final String paymentStatus;
  final int tokenNo;
  final String? channelName;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    this.date,
    required this.deliveryType,
    required this.customerType,
    this.customerId,
    this.customerName,
    this.tableId,
    this.tableTitle,
    this.floor,
    required this.status,
    required this.paymentStatus,
    required this.tokenNo,
    this.channelName,
    this.items = const [],
  });

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List?) ?? [];
    return OrderModel(
      id: _toInt(json['id']),
      date: json['date']?.toString(),
      deliveryType: (json['delivery_type'] ?? 'dinein').toString(),
      customerType: (json['customer_type'] ?? 'WALKIN').toString(),
      customerId: json['customer_id']?.toString(),
      customerName: json['customer_name']?.toString(),
      tableId: json['table_id'] != null ? _toInt(json['table_id']) : null,
      tableTitle: json['table_title']?.toString(),
      floor: json['floor']?.toString(),
      status: (json['status'] ?? 'created').toString(),
      paymentStatus: (json['payment_status'] ?? 'pending').toString(),
      tokenNo: _toInt(json['token_no']),
      channelName: json['channel_name']?.toString(),
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItemModel.fromJson)
          .toList(),
    );
  }
}

class TableOrderGroup {
  final int? tableId;
  final String? tableTitle;
  final String? floor;
  final List<OrderModel> orders;
  final List<int> orderIds;

  const TableOrderGroup({
    this.tableId,
    this.tableTitle,
    this.floor,
    this.orders = const [],
    this.orderIds = const [],
  });

  bool get isAllPaid =>
      orders.isNotEmpty && orders.every((o) => o.isPaid);

  String get displayTitle {
    if (tableTitle != null && tableTitle!.isNotEmpty) {
      return floor != null && floor!.isNotEmpty
          ? '$tableTitle ($floor)'
          : tableTitle!;
    }
    if (orders.isNotEmpty) {
      final first = orders.first;
      final type = first.deliveryType.toUpperCase();
      return 'Token #${first.tokenNo} • $type';
    }
    return 'Walk-in Order';
  }

  factory TableOrderGroup.fromJson(Map<String, dynamic> json) {
    final ordersList = ((json['orders'] as List?) ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
    final idsList = ((json['order_ids'] as List?) ?? [])
        .map(_toInt)
        .where((id) => id > 0)
        .toList();

    return TableOrderGroup(
      tableId: json['table_id'] != null ? _toInt(json['table_id']) : null,
      tableTitle: json['table_title']?.toString(),
      floor: json['floor']?.toString(),
      orders: ordersList,
      orderIds: idsList,
    );
  }
}

class OrderPaymentSummary {
  final double subtotal;
  final double taxTotal;
  final double serviceChargeTotal;
  final double total;
  final List<OrderModel> orders;

  const OrderPaymentSummary({
    required this.subtotal,
    required this.taxTotal,
    required this.serviceChargeTotal,
    required this.total,
    this.orders = const [],
  });

  factory OrderPaymentSummary.fromJson(Map<String, dynamic> json) {
    return OrderPaymentSummary(
      subtotal: _toDouble(json['subtotal']),
      taxTotal: _toDouble(json['taxTotal']),
      serviceChargeTotal: _toDouble(json['serviceChargeTotal']),
      total: _toDouble(json['total']),
      orders: ((json['orders'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OrderModel.fromJson)
          .toList(),
    );
  }
}
