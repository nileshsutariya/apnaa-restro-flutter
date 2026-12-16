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

class InvoicePaymentMethod {
  final int? paymentTypeId;
  final String title;
  final double amount;

  const InvoicePaymentMethod({
    this.paymentTypeId,
    required this.title,
    required this.amount,
  });

  factory InvoicePaymentMethod.fromJson(Map<String, dynamic> json) {
    return InvoicePaymentMethod(
      paymentTypeId: json['payment_type_id'] != null
          ? _toInt(json['payment_type_id'])
          : null,
      title: (json['payment_type_title'] ?? json['title'] ?? 'Payment').toString(),
      amount: _toDouble(json['amount']),
    );
  }
}

class InvoiceOrderRef {
  final int orderId;
  final String paymentStatus;
  final int tokenNo;

  const InvoiceOrderRef({
    required this.orderId,
    required this.paymentStatus,
    required this.tokenNo,
  });

  factory InvoiceOrderRef.fromJson(Map<String, dynamic> json) {
    return InvoiceOrderRef(
      orderId: _toInt(json['order_id']),
      paymentStatus: (json['payment_status'] ?? 'paid').toString(),
      tokenNo: _toInt(json['token_no']),
    );
  }
}

class InvoiceModel {
  final String invoiceId;
  final String? createdAt;
  final double subTotal;
  final double taxTotal;
  final double serviceChargeTotal;
  final double total;
  final int? tableId;
  final String? tableTitle;
  final String? floor;
  final String? deliveryType;
  final String? customerType;
  final String? customerId;
  final String? customerName;
  final String? email;
  final int? paymentTypeId;
  final bool isPartialPayment;
  final List<InvoicePaymentMethod> paymentMethods;
  final List<InvoiceOrderRef> orders;

  const InvoiceModel({
    required this.invoiceId,
    this.createdAt,
    required this.subTotal,
    required this.taxTotal,
    required this.serviceChargeTotal,
    required this.total,
    this.tableId,
    this.tableTitle,
    this.floor,
    this.deliveryType,
    this.customerType,
    this.customerId,
    this.customerName,
    this.email,
    this.paymentTypeId,
    this.isPartialPayment = false,
    this.paymentMethods = const [],
    this.orders = const [],
  });

  List<int> get orderIds => orders.map((o) => o.orderId).toList();

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final ptInfo = json['payment_type_info'];
    List<InvoicePaymentMethod> methods = [];
    bool partial = json['is_partial_payment'] == 1 ||
        json['is_partial_payment'] == true;

    if (ptInfo is Map<String, dynamic>) {
      partial = ptInfo['is_partial'] == true || partial;
      final mList = (ptInfo['methods'] as List?) ?? [];
      methods = mList
          .whereType<Map<String, dynamic>>()
          .map(InvoicePaymentMethod.fromJson)
          .toList();
    }

    return InvoiceModel(
      invoiceId: (json['invoice_id'] ?? '').toString(),
      createdAt: json['created_at']?.toString(),
      subTotal: _toDouble(json['sub_total']),
      taxTotal: _toDouble(json['tax_total']),
      serviceChargeTotal: _toDouble(json['service_charge_total']),
      total: _toDouble(json['total']),
      tableId: json['table_id'] != null ? _toInt(json['table_id']) : null,
      tableTitle: json['table_title']?.toString(),
      floor: json['floor']?.toString(),
      deliveryType: json['delivery_type']?.toString(),
      customerType: json['customer_type']?.toString(),
      customerId: json['customer_id']?.toString(),
      customerName: json['name']?.toString(),
      email: json['email']?.toString(),
      paymentTypeId: json['payment_type_id'] != null
          ? _toInt(json['payment_type_id'])
          : null,
      isPartialPayment: partial,
      paymentMethods: methods,
      orders: ((json['orders'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(InvoiceOrderRef.fromJson)
          .toList(),
    );
  }
}
