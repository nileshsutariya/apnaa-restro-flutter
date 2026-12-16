double _parseDouble(dynamic val) {
  if (val == null) return 0;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString()) ?? 0;
}

int _parseInt(dynamic val) {
  if (val == null) return 0;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString()) ?? 0;
}

bool _parseBool(dynamic val, {bool defaultValue = true}) {
  if (val == null) return defaultValue;
  if (val is bool) return val;
  if (val is num) return val == 1;
  return val.toString() == '1' || val.toString().toLowerCase() == 'true';
}

class CategoryModel {
  final int id;
  final String title;
  final bool isEnabled;

  const CategoryModel({
    required this.id,
    required this.title,
    this.isEnabled = true,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      isEnabled: _parseBool(json['is_enabled']),
    );
  }
}

class VariantModel {
  final int id;
  final int itemId;
  final String title;
  final double price;

  const VariantModel({
    required this.id,
    required this.itemId,
    required this.title,
    required this.price,
  });

  factory VariantModel.fromJson(Map<String, dynamic> json) {
    return VariantModel(
      id: _parseInt(json['id']),
      itemId: _parseInt(json['item_id']),
      title: (json['title'] ?? '').toString(),
      price: _parseDouble(json['price']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'item_id': itemId,
        'title': title,
        'price': price,
      };
}

class AddonModel {
  final int id;
  final int itemId;
  final String title;
  final double price;

  const AddonModel({
    required this.id,
    required this.itemId,
    required this.title,
    required this.price,
  });

  factory AddonModel.fromJson(Map<String, dynamic> json) {
    return AddonModel(
      id: _parseInt(json['id']),
      itemId: _parseInt(json['item_id']),
      title: (json['title'] ?? '').toString(),
      price: _parseDouble(json['price']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'item_id': itemId,
        'title': title,
        'price': price,
      };
}

class MenuItemModel {
  final int id;
  final String title;
  final String? description;
  final double price;
  final double? netPrice;
  final int? taxId;
  final String? taxTitle;
  final double taxRate;
  final String? taxType; // 'exclusive' | 'inclusive' | null
  final int? categoryId;
  final String? categoryTitle;
  final String? image;
  final bool isEnabled;
  final List<VariantModel> variants;
  final List<AddonModel> addons;
  final List<Map<String, dynamic>> recipeItems;

  const MenuItemModel({
    required this.id,
    required this.title,
    this.description,
    required this.price,
    this.netPrice,
    this.taxId,
    this.taxTitle,
    this.taxRate = 0,
    this.taxType,
    this.categoryId,
    this.categoryTitle,
    this.image,
    this.isEnabled = true,
    this.variants = const [],
    this.addons = const [],
    this.recipeItems = const [],
  });

  bool get hasOptions => variants.isNotEmpty || addons.isNotEmpty;

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: _parseInt(json['id']),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      price: _parseDouble(json['price']),
      netPrice: json['net_price'] != null ? _parseDouble(json['net_price']) : null,
      taxId: json['tax_id'] != null ? _parseInt(json['tax_id']) : null,
      taxTitle: json['tax_title']?.toString(),
      taxRate: _parseDouble(json['tax_rate']),
      taxType: json['tax_type']?.toString(),
      categoryId: (json['category_id'] ?? json['category']) != null
          ? _parseInt(json['category_id'] ?? json['category'])
          : null,
      categoryTitle: json['category_title']?.toString(),
      image: json['image']?.toString(),
      isEnabled: _parseBool(json['is_enabled']),
      variants: ((json['variants'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VariantModel.fromJson)
          .toList(),
      addons: ((json['addons'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AddonModel.fromJson)
          .toList(),
      recipeItems: ((json['recipeItems'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'net_price': netPrice,
        'tax_id': taxId,
        'tax_title': taxTitle,
        'tax_rate': taxRate,
        'tax_type': taxType,
        'category_id': categoryId,
        'category_title': categoryTitle,
        'image': image,
        'is_enabled': isEnabled ? 1 : 0,
        'variants': variants.map((v) => v.toJson()).toList(),
        'addons': addons.map((a) => a.toJson()).toList(),
        'recipeItems': recipeItems,
      };
}

class CartItemModel {
  final MenuItemModel menuItem;
  final VariantModel? selectedVariant;
  final List<AddonModel> selectedAddons;
  final int quantity;
  final String? notes;

  const CartItemModel({
    required this.menuItem,
    this.selectedVariant,
    this.selectedAddons = const [],
    this.quantity = 1,
    this.notes,
  });

  double get unitPrice {
    final base = selectedVariant?.price ?? menuItem.price;
    final addonsSum =
        selectedAddons.fold<double>(0, (sum, a) => sum + a.price);
    return base + addonsSum;
  }

  double get lineTotal => unitPrice * quantity;

  String get uniqueKey {
    final vId = selectedVariant?.id ?? 0;
    final aIds = selectedAddons.map((a) => a.id).toList()..sort();
    return '${menuItem.id}_${vId}_${aIds.join(",")}';
  }

  CartItemModel copyWith({
    int? quantity,
    String? notes,
  }) {
    return CartItemModel(
      menuItem: menuItem,
      selectedVariant: selectedVariant,
      selectedAddons: selectedAddons,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toOrderJson() {
    return {
      'id': menuItem.id,
      'title': menuItem.title,
      'price': unitPrice,
      'variant_id': selectedVariant?.id,
      'variant': selectedVariant?.toJson(),
      'addons_ids': selectedAddons.map((a) => a.id).toList(),
      'addons': selectedAddons.map((a) => a.toJson()).toList(),
      'quantity': quantity,
      'notes': (notes != null && notes!.trim().isNotEmpty) ? notes!.trim() : null,
      'tax_id': menuItem.taxId,
      'tax_title': menuItem.taxTitle,
      'tax_rate': menuItem.taxRate,
      'tax_type': menuItem.taxType,
      'recipeItems': menuItem.recipeItems,
    };
  }

  Map<String, dynamic> toDraftJson() => {
        'menuItem': menuItem.toJson(),
        'selectedVariant': selectedVariant?.toJson(),
        'selectedAddons': selectedAddons.map((a) => a.toJson()).toList(),
        'quantity': quantity,
        'notes': notes,
      };

  factory CartItemModel.fromDraftJson(Map<String, dynamic> json) {
    return CartItemModel(
      menuItem: MenuItemModel.fromJson(
          Map<String, dynamic>.from(json['menuItem'] as Map)),
      selectedVariant: json['selectedVariant'] is Map
          ? VariantModel.fromJson(
              Map<String, dynamic>.from(json['selectedVariant'] as Map))
          : null,
      selectedAddons: ((json['selectedAddons'] as List?) ?? [])
          .whereType<Map>()
          .map((a) => AddonModel.fromJson(Map<String, dynamic>.from(a)))
          .toList(),
      quantity: _parseInt(json['quantity']) == 0 ? 1 : _parseInt(json['quantity']),
      notes: json['notes']?.toString(),
    );
  }
}
