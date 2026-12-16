import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/network/socket_service.dart';
import '../core/storage/local_storage.dart';
import '../models/customer_model.dart';
import '../models/menu_model.dart';
import '../models/order_model.dart';
import '../models/settings_model.dart';

class PosDraftModel {
  final String name;
  final String date;
  final List<CartItemModel> cart;

  const PosDraftModel({
    required this.name,
    required this.date,
    required this.cart,
  });

  Map<String, dynamic> toJson() => {
        'nameRef': name,
        'date': date,
        'cart': cart.map((c) => c.toDraftJson()).toList(),
      };

  factory PosDraftModel.fromJson(Map<String, dynamic> json) {
    final rawCart = (json['cart'] as List?) ?? [];
    return PosDraftModel(
      name: (json['nameRef'] ?? 'Draft').toString(),
      date: (json['date'] ?? '').toString(),
      cart: rawCart
          .whereType<Map>()
          .map((c) => CartItemModel.fromDraftJson(Map<String, dynamic>.from(c)))
          .toList(),
    );
  }
}

class PosSummary {
  final double itemsTotal;
  final double taxTotal;
  final double serviceChargeTotal;
  final double payableTotal;

  const PosSummary({
    required this.itemsTotal,
    required this.taxTotal,
    required this.serviceChargeTotal,
    required this.payableTotal,
  });
}

class PosProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;

  List<CategoryModel> _categories = [];
  List<MenuItemModel> _menuItems = [];
  List<PaymentTypeModel> _paymentTypes = [];
  List<StoreTableModel> _storeTables = [];
  StoreSettingsModel? _storeSettings;
  double _serviceChargePercent = 0;

  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  String _deliveryType = 'dinein'; // dinein | delivery | takeaway
  StoreTableModel? _selectedTable;
  CustomerModel? _selectedCustomer;
  String _customerType = 'WALKIN';

  List<CartItemModel> _cart = [];
  List<PosDraftModel> _drafts = [];
  int _qrOrdersCount = 0;
  List<OrderModel> _qrOrders = [];
  int? _selectedQrOrderId;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  List<CategoryModel> get categories =>
      _categories.where((c) => c.isEnabled).toList();
  List<PaymentTypeModel> get paymentTypes => _paymentTypes;
  List<StoreTableModel> get storeTables => _storeTables;
  StoreSettingsModel? get storeSettings => _storeSettings;
  String get currencyCode => _storeSettings?.currency ?? 'INR';
  double get serviceChargePercent => _serviceChargePercent;

  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  String get deliveryType => _deliveryType;
  StoreTableModel? get selectedTable => _selectedTable;
  CustomerModel? get selectedCustomer => _selectedCustomer;
  String get customerType => _customerType;

  List<CartItemModel> get cart => _cart;
  int get totalCartItems =>
      _cart.fold<int>(0, (sum, item) => sum + item.quantity);
  List<PosDraftModel> get drafts => _drafts;
  int get qrOrdersCount => _qrOrdersCount;
  List<OrderModel> get qrOrders => _qrOrders;
  int? get selectedQrOrderId => _selectedQrOrderId;

  List<MenuItemModel> get filteredMenuItems {
    return _menuItems.where((item) {
      if (!item.isEnabled) return false;
      final matchesCategory = _selectedCategoryId == 'all' ||
          item.categoryId?.toString() == _selectedCategoryId;
      final matchesSearch = _searchQuery.trim().isEmpty ||
          item.title.toLowerCase().contains(_searchQuery.trim().toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  PosSummary get summary {
    double itemsTotal = 0;
    double taxTotal = 0;
    double serviceChargeTotal = 0;
    double payableTotal = 0;

    for (final item in _cart) {
      final taxRate = item.menuItem.taxRate;
      final taxType = item.menuItem.taxType;
      final itemPrice = item.unitPrice * item.quantity;

      if (taxType == 'exclusive') {
        final tax = (itemPrice * taxRate) / 100;
        taxTotal += tax;
        itemsTotal += itemPrice;
        payableTotal += itemPrice + tax;
      } else if (taxType == 'inclusive') {
        final tax = itemPrice - (itemPrice * (100 / (100 + taxRate)));
        final priceWithoutTax = itemPrice - tax;
        taxTotal += tax;
        itemsTotal += priceWithoutTax;
        payableTotal += itemPrice;
      } else {
        itemsTotal += itemPrice;
        payableTotal += itemPrice;
      }
    }

    if (_serviceChargePercent > 0) {
      final sc = (itemsTotal * _serviceChargePercent) / 100;
      serviceChargeTotal += sc;
      payableTotal += sc;
    }

    return PosSummary(
      itemsTotal: itemsTotal,
      taxTotal: taxTotal,
      serviceChargeTotal: serviceChargeTotal,
      payableTotal: payableTotal,
    );
  }

  Future<void> initPOS() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get('/pos/init');
      final data = Map<String, dynamic>.from(res.data as Map);

      _categories = ((data['categories'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();

      _menuItems = ((data['menuItems'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(MenuItemModel.fromJson)
          .toList();

      _paymentTypes = ((data['paymentTypes'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(PaymentTypeModel.fromJson)
          .toList();

      _storeTables = ((data['storeTables'] as List?) ?? [])
          .whereType<Map<String, dynamic>>()
          .map(StoreTableModel.fromJson)
          .toList();

      if (data['storeSettings'] is Map<String, dynamic>) {
        _storeSettings = StoreSettingsModel.fromJson(
          data['storeSettings'] as Map<String, dynamic>,
        );
      }

      _serviceChargePercent =
          double.tryParse(data['serviceCharge']?.toString() ?? '0') ?? 0;

      _loadDrafts();
      await fetchQROrdersCount();
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to initialize POS.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _loadDrafts() {
    _drafts = LocalStorage.getDrafts().map(PosDraftModel.fromJson).toList();
  }

  Future<void> fetchQROrdersCount() async {
    try {
      final res = await ApiClient.instance.dio.get('/pos/qrorders/count');
      if (res.data is Map) {
        _qrOrdersCount =
            int.tryParse(res.data['totalQROrders']?.toString() ?? '0') ?? 0;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> fetchQROrders() async {
    try {
      final res = await ApiClient.instance.dio.get('/pos/qrorders');
      if (res.data is List) {
        _qrOrders = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(OrderModel.fromJson)
            .toList();
        _qrOrdersCount = _qrOrders.length;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> cancelQROrder(int orderId) async {
    await ApiClient.instance.dio.post(
      '/pos/qrorders/update-status/$orderId',
      data: {'status': 'cancelled'},
    );
    await fetchQROrders();
  }

  Future<void> cancelAllQROrders() async {
    await ApiClient.instance.dio.post('/pos/qrorders/cancel-all');
    _qrOrders = [];
    _qrOrdersCount = 0;
    notifyListeners();
  }

  void loadQROrderToCart(OrderModel qrOrder) {
    final loadedCart = <CartItemModel>[];
    for (final oi in qrOrder.items) {
      final matchedMenu = _menuItems.firstWhere(
        (m) => m.id == oi.itemId,
        orElse: () => MenuItemModel(
          id: oi.itemId,
          title: oi.itemTitle,
          price: oi.price,
        ),
      );

      VariantModel? variant;
      if (oi.variantId != null) {
        variant = matchedMenu.variants
            .where((v) => v.id == oi.variantId)
            .cast<VariantModel?>()
            .firstWhere((_) => true, orElse: () => null);
        variant ??= VariantModel(
          id: oi.variantId!,
          itemId: oi.itemId,
          title: oi.variantTitle ?? 'Variant',
          price: oi.price,
        );
      }

      loadedCart.add(CartItemModel(
        menuItem: matchedMenu,
        selectedVariant: variant,
        selectedAddons: oi.addons,
        quantity: oi.quantity,
        notes: oi.notes,
      ));
    }

    _cart = loadedCart;
    _selectedQrOrderId = qrOrder.id;
    _customerType = qrOrder.customerType;
    if (qrOrder.customerId != null && qrOrder.customerId!.isNotEmpty) {
      _selectedCustomer = CustomerModel(
        phone: qrOrder.customerId!,
        name: qrOrder.customerName ?? qrOrder.customerId!,
      );
    }
    if (qrOrder.tableId != null) {
      _deliveryType = 'dinein';
      _selectedTable = _storeTables
          .where((t) => t.id == qrOrder.tableId)
          .cast<StoreTableModel?>()
          .firstWhere((_) => true, orElse: () => null);
    }
    notifyListeners();
  }

  void setCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDeliveryType(String type) {
    _deliveryType = type;
    if (type != 'dinein') {
      _selectedTable = null;
    }
    notifyListeners();
  }

  void setSelectedTable(StoreTableModel? table) {
    _selectedTable = table;
    notifyListeners();
  }

  void setSelectedCustomer(CustomerModel? customer) {
    _selectedCustomer = customer;
    _customerType = customer != null ? 'CUSTOMER' : 'WALKIN';
    notifyListeners();
  }

  void clearCustomer() {
    _selectedCustomer = null;
    _customerType = 'WALKIN';
    notifyListeners();
  }

  void addToCart(
    MenuItemModel item, {
    VariantModel? variant,
    List<AddonModel> addons = const [],
    String? notes,
  }) {
    final newItem = CartItemModel(
      menuItem: item,
      selectedVariant: variant,
      selectedAddons: addons,
      quantity: 1,
      notes: notes,
    );

    final idx = _cart.indexWhere((c) => c.uniqueKey == newItem.uniqueKey);
    if (idx != -1) {
      _cart[idx] = _cart[idx].copyWith(quantity: _cart[idx].quantity + 1);
    } else {
      _cart.add(newItem);
    }
    notifyListeners();
  }

  void incrementCartItem(int index) {
    if (index < 0 || index >= _cart.length) return;
    _cart[index] = _cart[index].copyWith(quantity: _cart[index].quantity + 1);
    notifyListeners();
  }

  void decrementCartItem(int index) {
    if (index < 0 || index >= _cart.length) return;
    final current = _cart[index].quantity;
    if (current <= 1) {
      _cart.removeAt(index);
    } else {
      _cart[index] = _cart[index].copyWith(quantity: current - 1);
    }
    notifyListeners();
  }

  void updateCartItemNotes(int index, String? notes) {
    if (index < 0 || index >= _cart.length) return;
    _cart[index] = _cart[index].copyWith(notes: notes ?? '');
    notifyListeners();
  }

  void clearCart() {
    _cart = [];
    _selectedCustomer = null;
    _customerType = 'WALKIN';
    _selectedTable = null;
    _selectedQrOrderId = null;
    notifyListeners();
  }

  Future<void> saveCurrentAsDraft(String title) async {
    if (_cart.isEmpty) return;
    final draft = PosDraftModel(
      name: title.trim().isEmpty ? 'Order Draft' : title.trim(),
      date: DateTime.now().toLocal().toString().substring(0, 16),
      cart: List.from(_cart),
    );
    _drafts.add(draft);
    await LocalStorage.saveDrafts(_drafts.map((d) => d.toJson()).toList());
    _cart = [];
    notifyListeners();
  }

  Future<void> loadDraft(int index) async {
    if (index < 0 || index >= _drafts.length) return;
    _cart = List.from(_drafts[index].cart);
    _drafts.removeAt(index);
    await LocalStorage.saveDrafts(_drafts.map((d) => d.toJson()).toList());
    notifyListeners();
  }

  Future<void> deleteDraft(int index) async {
    if (index < 0 || index >= _drafts.length) return;
    _drafts.removeAt(index);
    await LocalStorage.saveDrafts(_drafts.map((d) => d.toJson()).toList());
    notifyListeners();
  }

  Future<Map<String, dynamic>?> sendToKitchen(int? tenantId) async {
    if (_cart.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return null;
    }
    if (_deliveryType == 'dinein' && _selectedTable == null) {
      _error = 'Please select a table for Dine In';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.post(
        '/pos/create-order',
        data: {
          'cart': _cart.map((c) => c.toOrderJson()).toList(),
          'deliveryType': _deliveryType,
          'customerType': _customerType,
          'customerId': _selectedCustomer != null
              ? {'phone': _selectedCustomer!.phone, 'name': _selectedCustomer!.name}
              : null,
          'tableId': _selectedTable?.id,
          'selectedQrOrderItem': _selectedQrOrderId,
        },
      );

      final data = Map<String, dynamic>.from(res.data as Map);
      if (tenantId != null) {
        SocketService.instance.emitNewOrder(
          tokenNo: data['tokenNo'],
          orderId: data['orderId'],
          tenantId: tenantId,
        );
      }
      clearCart();
      await fetchQROrdersCount();
      return data;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to send order to kitchen.',
      );
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> payAndCreateOrder({
    required int paymentTypeId,
    int? tenantId,
  }) async {
    if (_cart.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return null;
    }
    if (_deliveryType == 'dinein' && _selectedTable == null) {
      _error = 'Please select a table for Dine In';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final sum = summary;
      final res = await ApiClient.instance.dio.post(
        '/pos/create-order-and-invoice',
        data: {
          'cart': _cart.map((c) => c.toOrderJson()).toList(),
          'deliveryType': _deliveryType,
          'customerType': _customerType,
          'customerId': _selectedCustomer != null
              ? {'phone': _selectedCustomer!.phone, 'name': _selectedCustomer!.name}
              : null,
          'tableId': _selectedTable?.id,
          'netTotal': sum.itemsTotal,
          'taxTotal': sum.taxTotal,
          'serviceChargeTotal': sum.serviceChargeTotal,
          'total': sum.payableTotal,
          'selectedQrOrderItem': _selectedQrOrderId,
          'selectedPaymentType': paymentTypeId,
        },
      );

      final data = Map<String, dynamic>.from(res.data as Map);
      if (tenantId != null) {
        SocketService.instance.emitNewOrder(
          tokenNo: data['tokenNo'],
          orderId: data['orderId'],
          tenantId: tenantId,
        );
      }
      clearCart();
      await fetchQROrdersCount();
      return data;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to process payment and create order.',
      );
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> payPartialAndCreateOrder({
    required List<Map<String, dynamic>> partialPayments,
    int? tenantId,
  }) async {
    if (_cart.isEmpty) {
      _error = 'Cart is empty';
      notifyListeners();
      return null;
    }
    if (_deliveryType == 'dinein' && _selectedTable == null) {
      _error = 'Please select a table for Dine In';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _error = null;
    notifyListeners();

    try {
      final sum = summary;
      final res = await ApiClient.instance.dio.post(
        '/pos/create-order-invoice-partial',
        data: {
          'cartItems': _cart.map((c) => c.toOrderJson()).toList(),
          'deliveryType': _deliveryType,
          'customerType': _customerType,
          'customer': _selectedCustomer != null
              ? {'phone': _selectedCustomer!.phone, 'name': _selectedCustomer!.name}
              : null,
          'tableId': _selectedTable?.id,
          'itemsTotal': sum.itemsTotal,
          'taxTotal': sum.taxTotal,
          'serviceChargeTotal': sum.serviceChargeTotal,
          'payableTotal': sum.payableTotal,
          'selectedQrOrderItem': _selectedQrOrderId,
          'partialPayments': partialPayments,
        },
      );

      final data = Map<String, dynamic>.from(res.data as Map);
      if (tenantId != null) {
        SocketService.instance.emitNewOrder(
          tokenNo: data['tokenNo'],
          orderId: data['orderId'],
          tenantId: tenantId,
        );
      }
      clearCart();
      await fetchQROrdersCount();
      return data;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to process split payment.',
      );
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
