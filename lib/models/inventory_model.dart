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

class InventoryStatusCounts {
  final int inCount;
  final int lowCount;
  final int outCount;

  const InventoryStatusCounts({
    this.inCount = 0,
    this.lowCount = 0,
    this.outCount = 0,
  });

  int get total => inCount + lowCount + outCount;

  factory InventoryStatusCounts.fromJson(Map<String, dynamic> json) {
    return InventoryStatusCounts(
      inCount: _toInt(json['in']),
      lowCount: _toInt(json['low']),
      outCount: _toInt(json['out']),
    );
  }
}

class InventoryItemModel {
  final int id;
  final String title;
  final double quantity;
  final String unit;
  final double minQuantityThreshold;
  final int expireDays;
  final String status; // in | low | out
  final String? updatedAt;

  const InventoryItemModel({
    required this.id,
    required this.title,
    required this.quantity,
    required this.unit,
    required this.minQuantityThreshold,
    required this.expireDays,
    required this.status,
    this.updatedAt,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      quantity: _toDouble(json['quantity']),
      unit: (json['unit'] ?? '').toString(),
      minQuantityThreshold: _toDouble(json['min_quantity_threshold']),
      expireDays: _toInt(json['expire_days']),
      status: (json['status'] ?? 'in').toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }
}

class InventoryLogModel {
  final int id;
  final int inventoryItemId;
  final String itemTitle;
  final String unit;
  final String type; // IN | OUT | WASTAGE
  final double quantityChange;
  final double previousQuantity;
  final double newQuantity;
  final String? note;
  final String? createdBy;
  final String? createdAt;

  const InventoryLogModel({
    required this.id,
    required this.inventoryItemId,
    required this.itemTitle,
    required this.unit,
    required this.type,
    required this.quantityChange,
    required this.previousQuantity,
    required this.newQuantity,
    this.note,
    this.createdBy,
    this.createdAt,
  });

  factory InventoryLogModel.fromJson(Map<String, dynamic> json) {
    return InventoryLogModel(
      id: _toInt(json['id']),
      inventoryItemId: _toInt(json['inventory_item_id']),
      itemTitle: (json['title'] ?? json['item_title'] ?? 'Item').toString(),
      unit: (json['unit'] ?? '').toString(),
      type: (json['type'] ?? 'IN').toString(),
      quantityChange: _toDouble(json['quantity_change']),
      previousQuantity: _toDouble(json['previous_quantity']),
      newQuantity: _toDouble(json['new_quantity']),
      note: json['note']?.toString(),
      createdBy: json['created_by']?.toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
