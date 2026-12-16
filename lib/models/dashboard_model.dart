import 'reservation_model.dart';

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

class TopSellingItemModel {
  final int id;
  final String title;
  final double price;
  final double netPrice;
  final String? image;
  final int ordersCount;

  const TopSellingItemModel({
    required this.id,
    required this.title,
    required this.price,
    required this.netPrice,
    this.image,
    required this.ordersCount,
  });

  factory TopSellingItemModel.fromJson(Map<String, dynamic> json) {
    return TopSellingItemModel(
      id: _toInt(json['id']),
      title: (json['title'] ?? 'Item').toString(),
      price: _toDouble(json['price']),
      netPrice: _toDouble(json['net_price']),
      image: json['image']?.toString(),
      ordersCount: _toInt(json['orders_count'] ?? json['quantity_sold']),
    );
  }
}

class DashboardModel {
  final int ordersCount;
  final int newCustomerCount;
  final int repeatedCustomerCount;
  final String? currency;
  final List<ReservationModel> reservations;
  final List<TopSellingItemModel> topSellingItems;
  final double? todayRevenue;
  final double? averageOrderValue;
  final double? taxCollected;
  final double? serviceChargeTotal;

  const DashboardModel({
    required this.ordersCount,
    required this.newCustomerCount,
    required this.repeatedCustomerCount,
    this.currency,
    this.reservations = const [],
    this.topSellingItems = const [],
    this.todayRevenue,
    this.averageOrderValue,
    this.taxCollected,
    this.serviceChargeTotal,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    final resList = (json['reservations'] as List?) ?? [];
    final topList = (json['topSellingItems'] as List?) ?? [];
    final todayRevMap = json['todayRevenue'] as Map<String, dynamic>?;

    return DashboardModel(
      ordersCount: _toInt(json['ordersCount']),
      newCustomerCount: _toInt(json['newCustomerCount']),
      repeatedCustomerCount: _toInt(json['repeatedCustomerCount']),
      currency: json['currency']?.toString(),
      reservations: resList
          .whereType<Map<String, dynamic>>()
          .map(ReservationModel.fromJson)
          .toList(),
      topSellingItems: topList
          .whereType<Map<String, dynamic>>()
          .map(TopSellingItemModel.fromJson)
          .toList(),
      todayRevenue: todayRevMap != null
          ? _toDouble(todayRevMap['total_revenue'])
          : null,
      averageOrderValue: todayRevMap != null
          ? _toDouble(todayRevMap['average_order_value'])
          : null,
      taxCollected:
          todayRevMap != null ? _toDouble(todayRevMap['tax_total']) : null,
      serviceChargeTotal: todayRevMap != null
          ? _toDouble(todayRevMap['service_charge_total'])
          : null,
    );
  }

  DashboardModel copyWith({
    double? todayRevenue,
    double? averageOrderValue,
    double? taxCollected,
    double? serviceChargeTotal,
  }) {
    return DashboardModel(
      ordersCount: ordersCount,
      newCustomerCount: newCustomerCount,
      repeatedCustomerCount: repeatedCustomerCount,
      currency: currency,
      reservations: reservations,
      topSellingItems: topSellingItems,
      todayRevenue: todayRevenue ?? this.todayRevenue,
      averageOrderValue: averageOrderValue ?? this.averageOrderValue,
      taxCollected: taxCollected ?? this.taxCollected,
      serviceChargeTotal: serviceChargeTotal ?? this.serviceChargeTotal,
    );
  }
}
