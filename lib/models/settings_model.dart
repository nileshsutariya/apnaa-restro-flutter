int _toInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? 0;
}

double _toDouble(dynamic val) {
  if (val == null) return 0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0;
}

bool _toBool(dynamic val) {
  if (val == null) return false;
  if (val is bool) return val;
  if (val is num) return val == 1;
  return val.toString() == '1' || val.toString().toLowerCase() == 'true';
}

class StoreSettingsModel {
  final String? storeImage;
  final String? storeName;
  final String? address;
  final String? phone;
  final String? email;
  final String? currency;
  final String? timezone;
  final String? resetTokenTime;
  final bool isQRMenuEnabled;
  final bool isQROrderEnabled;
  final String? uniqueQRCode;
  final bool isFeedbackEnabled;
  final String? uniqueId;

  const StoreSettingsModel({
    this.storeImage,
    this.storeName,
    this.address,
    this.phone,
    this.email,
    this.currency,
    this.timezone,
    this.resetTokenTime,
    this.isQRMenuEnabled = false,
    this.isQROrderEnabled = false,
    this.uniqueQRCode,
    this.isFeedbackEnabled = false,
    this.uniqueId,
  });

  factory StoreSettingsModel.fromJson(Map<String, dynamic> json) {
    return StoreSettingsModel(
      storeImage: (json['storeImage'] ?? json['store_image'])?.toString(),
      storeName: (json['storeName'] ?? json['store_name'])?.toString(),
      address: json['address']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      currency: json['currency']?.toString(),
      timezone: json['timezone']?.toString(),
      resetTokenTime:
          (json['resetTokenTime'] ?? json['reset_token_time'])?.toString(),
      isQRMenuEnabled:
          _toBool(json['isQRMenuEnabled'] ?? json['is_qr_menu_enabled']),
      isQROrderEnabled:
          _toBool(json['isQROrderEnabled'] ?? json['is_qr_order_enabled']),
      uniqueQRCode:
          (json['uniqueQRCode'] ?? json['unique_qr_code'])?.toString(),
      isFeedbackEnabled:
          _toBool(json['isFeedbackEnabled'] ?? json['is_feedback_enabled']),
      uniqueId: (json['uniqueId'] ?? json['unique_id'])?.toString(),
    );
  }
}

class StoreTableModel {
  final int id;
  final String? encryptedId;
  final String tableTitle;
  final String floor;
  final int seatingCapacity;

  const StoreTableModel({
    required this.id,
    this.encryptedId,
    required this.tableTitle,
    required this.floor,
    required this.seatingCapacity,
  });

  factory StoreTableModel.fromJson(Map<String, dynamic> json) {
    return StoreTableModel(
      id: _toInt(json['id']),
      encryptedId: json['encrypted_id']?.toString(),
      tableTitle: (json['table_title'] ?? '').toString(),
      floor: (json['floor'] ?? '').toString(),
      seatingCapacity: _toInt(json['seating_capacity']),
    );
  }
}

class PaymentTypeModel {
  final int id;
  final String title;
  final bool isActive;
  final String? icon;

  const PaymentTypeModel({
    required this.id,
    required this.title,
    this.isActive = true,
    this.icon,
  });

  factory PaymentTypeModel.fromJson(Map<String, dynamic> json) {
    return PaymentTypeModel(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      isActive: _toBool(json['is_active']),
      icon: json['icon']?.toString(),
    );
  }
}

class TaxModel {
  final int id;
  final String title;
  final double rate;
  final String type; // inclusive | exclusive

  const TaxModel({
    required this.id,
    required this.title,
    required this.rate,
    required this.type,
  });

  factory TaxModel.fromJson(Map<String, dynamic> json) {
    return TaxModel(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      rate: _toDouble(json['rate']),
      type: (json['type'] ?? 'exclusive').toString(),
    );
  }
}

class StaffUserModel {
  final String username;
  final String name;
  final String role;
  final String? designation;
  final String? phone;
  final String? email;
  final List<String> scopes;

  const StaffUserModel({
    required this.username,
    required this.name,
    required this.role,
    this.designation,
    this.phone,
    this.email,
    this.scopes = const [],
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory StaffUserModel.fromJson(Map<String, dynamic> json) {
    final rawScope = (json['scope'] ?? '').toString();
    return StaffUserModel(
      username: (json['username'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(),
      designation: json['designation']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      scopes: rawScope
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }
}
