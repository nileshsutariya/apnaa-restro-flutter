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

class ReportPaymentMix {
  final String title;
  final double total;

  const ReportPaymentMix({required this.title, required this.total});

  factory ReportPaymentMix.fromJson(Map<String, dynamic> json) {
    return ReportPaymentMix(
      title: (json['title'] ?? json['payment_type'] ?? 'Other').toString(),
      total: _toDouble(json['total']),
    );
  }
}

class ReportTopItem {
  final int id;
  final String title;
  final int ordersCount;
  final double price;

  const ReportTopItem({
    required this.id,
    required this.title,
    required this.ordersCount,
    required this.price,
  });

  factory ReportTopItem.fromJson(Map<String, dynamic> json) {
    return ReportTopItem(
      id: _toInt(json['id']),
      title: (json['title'] ?? 'Item').toString(),
      ordersCount: _toInt(json['orders_count'] ?? json['quantity_sold']),
      price: _toDouble(json['price']),
    );
  }
}

class ReportSummaryModel {
  final int ordersCount;
  final int newCustomers;
  final int repeatedCustomers;
  final String? currency;
  final double averageOrderValue;
  final int totalCustomers;
  final double netRevenue;
  final double taxTotal;
  final double serviceChargeTotal;
  final double revenueTotal;
  final List<ReportTopItem> topSellingItems;
  final List<ReportPaymentMix> paymentTypes;

  const ReportSummaryModel({
    this.ordersCount = 0,
    this.newCustomers = 0,
    this.repeatedCustomers = 0,
    this.currency,
    this.averageOrderValue = 0,
    this.totalCustomers = 0,
    this.netRevenue = 0,
    this.taxTotal = 0,
    this.serviceChargeTotal = 0,
    this.revenueTotal = 0,
    this.topSellingItems = const [],
    this.paymentTypes = const [],
  });

  factory ReportSummaryModel.fromJson(Map<String, dynamic> json) {
    return ReportSummaryModel(
      ordersCount: _toInt(json['ordersCount']),
      newCustomers: _toInt(json['newCustomers']),
      repeatedCustomers: _toInt(json['repeatedCustomers']),
      currency: json['currency']?.toString(),
      averageOrderValue: _toDouble(json['averageOrderValue']),
      totalCustomers: _toInt(json['totalCustomers']),
      netRevenue: _toDouble(json['netRevenue']),
      taxTotal: _toDouble(json['taxTotal']),
      serviceChargeTotal: _toDouble(json['serviceChargeTotal']),
      revenueTotal: _toDouble(json['revenueTotal']),
      topSellingItems: ((json['topSellingItems'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ReportTopItem.fromJson)
          .toList(),
      paymentTypes: ((json['totalPaymentsByPaymentTypes'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ReportPaymentMix.fromJson)
          .toList(),
    );
  }
}
