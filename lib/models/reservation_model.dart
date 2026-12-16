int _toInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? 0;
}

class ReservationModel {
  final int id;
  final String customerId;
  final String? customerName;
  final String date;
  final int? tableId;
  final String? tableTitle;
  final String status;
  final String? notes;
  final int peopleCount;
  final String? uniqueCode;

  const ReservationModel({
    required this.id,
    required this.customerId,
    this.customerName,
    required this.date,
    this.tableId,
    this.tableTitle,
    required this.status,
    this.notes,
    required this.peopleCount,
    this.uniqueCode,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: _toInt(json['id']),
      customerId: (json['customer_id'] ?? '').toString(),
      customerName: json['customer_name']?.toString(),
      date: (json['date'] ?? '').toString(),
      tableId: json['table_id'] != null ? _toInt(json['table_id']) : null,
      tableTitle: json['table_title']?.toString(),
      status: (json['status'] ?? 'booked').toString(),
      notes: json['notes']?.toString(),
      peopleCount: _toInt(json['people_count']),
      uniqueCode: json['unique_code']?.toString(),
    );
  }
}
