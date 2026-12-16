import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/invoice_model.dart';
import '../models/order_model.dart';
import '../models/settings_model.dart';

class InvoicesProvider extends ChangeNotifier {
  List<InvoiceModel> _invoices = [];
  StoreSettingsModel? _storeSettings;
  PrintSettingsModel? _printSettings;
  bool _isLoading = false;
  String? _error;
  String _filterType = 'today';

  List<InvoiceModel> get invoices => _invoices;
  StoreSettingsModel? get storeSettings => _storeSettings;
  PrintSettingsModel? get printSettings => _printSettings;
  String get currency => _storeSettings?.currency ?? 'INR';
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterType => _filterType;

  Future<void> initAndFetch({String type = 'today', String? from, String? to}) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        ApiClient.instance.dio.get('/invoices/init'),
        ApiClient.instance.dio.get(
          '/invoices',
          queryParameters: {
            'type': type,
            if (from != null) 'from': from,
            if (to != null) 'to': to,
          },
        ),
      ]);

      final initData = results[0].data;
      if (initData is Map<String, dynamic>) {
        if (initData['storeSettings'] is Map<String, dynamic>) {
          _storeSettings = StoreSettingsModel.fromJson(
            initData['storeSettings'] as Map<String, dynamic>,
          );
        }
        if (initData['printSettings'] is Map<String, dynamic>) {
          final ps = initData['printSettings'] as Map<String, dynamic>;
          _printSettings = PrintSettingsModel(
            pageFormat: ps['page_format']?.toString(),
            header: ps['header']?.toString(),
            footer: ps['footer']?.toString(),
            showNotes: ps['show_notes'] == 1 || ps['show_notes'] == true,
            isEnablePrint: ps['is_enable_print'] == 1 || ps['is_enable_print'] == true,
            showStoreDetails: ps['show_store_details'] == 1 || ps['show_store_details'] == true,
            showCustomerDetails: ps['show_customer_details'] == 1 || ps['show_customer_details'] == true,
            printToken: ps['print_token'] == 1 || ps['print_token'] == true,
          );
        }
      }

      if (results[1].data is List) {
        _invoices = (results[1].data as List)
            .whereType<Map<String, dynamic>>()
            .map(InvoiceModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load invoices.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchInvoices({required String type, String? from, String? to}) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/invoices',
        queryParameters: {
          'type': type,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );
      if (res.data is List) {
        _invoices = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(InvoiceModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load invoices.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchInvoices(String query) async {
    if (query.trim().isEmpty) {
      return fetchInvoices(type: _filterType);
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/invoices/search',
        queryParameters: {'q': query.trim()},
      );
      if (res.data is List) {
        _invoices = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(InvoiceModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to search invoices.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OrderPaymentSummary?> fetchInvoiceOrders(InvoiceModel invoice) async {
    if (invoice.orderIds.isEmpty) return null;
    try {
      final res = await ApiClient.instance.dio.post(
        '/invoices/orders',
        data: {
          'orderIds': invoice.orderIds,
          'invoiceId': invoice.invoiceId,
        },
      );
      if (res.data is Map<String, dynamic>) {
        return OrderPaymentSummary.fromJson(
          res.data as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return null;
  }
}

class PrintSettingsModel {
  final String? pageFormat;
  final String? header;
  final String? footer;
  final bool showNotes;
  final bool isEnablePrint;
  final bool showStoreDetails;
  final bool showCustomerDetails;
  final bool printToken;

  const PrintSettingsModel({
    this.pageFormat,
    this.header,
    this.footer,
    this.showNotes = true,
    this.isEnablePrint = true,
    this.showStoreDetails = true,
    this.showCustomerDetails = true,
    this.printToken = true,
  });
}
