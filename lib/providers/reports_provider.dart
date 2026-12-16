import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/report_model.dart';

class ReportsProvider extends ChangeNotifier {
  ReportSummaryModel? _summary;
  bool _isLoading = false;
  String? _error;
  String _filterType = 'today';

  ReportSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterType => _filterType;

  Future<void> fetchReports({
    String type = 'today',
    String? from,
    String? to,
  }) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/reports',
        queryParameters: {
          'type': type,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );
      if (res.data is Map<String, dynamic>) {
        _summary = ReportSummaryModel.fromJson(
          res.data as Map<String, dynamic>,
        );
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load reports.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
