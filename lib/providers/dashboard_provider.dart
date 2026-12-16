import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/dashboard_model.dart';
import '../models/report_model.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardModel? _data;
  bool _isLoading = false;
  String? _error;

  DashboardModel? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboard({bool includeTodayReport = false}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get('/dashboard');
      var model = DashboardModel.fromJson(
        Map<String, dynamic>.from(res.data as Map),
      );

      if (includeTodayReport && model.todayRevenue == null) {
        try {
          final repRes = await ApiClient.instance.dio.get(
            '/reports',
            queryParameters: {'type': 'today'},
          );
          if (repRes.data is Map<String, dynamic>) {
            final rep = ReportSummaryModel.fromJson(
              repRes.data as Map<String, dynamic>,
            );
            model = model.copyWith(
              todayRevenue: rep.revenueTotal,
              averageOrderValue: rep.averageOrderValue,
              taxCollected: rep.taxTotal,
              serviceChargeTotal: rep.serviceChargeTotal,
            );
          }
        } catch (_) {
          // Reports scope might be restricted; keep core dashboard data
        }
      }

      _data = model;
    } catch (e) {
      _error = ApiClient.extractErrorMessage(
        e,
        fallback: 'Failed to load dashboard data.',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
