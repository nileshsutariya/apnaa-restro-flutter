import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../models/feedback_model.dart';

class FeedbackProvider extends ChangeNotifier {
  FeedbackSummaryModel? _summary;
  List<FeedbackItemModel> _feedbacks = [];
  bool _isLoading = false;
  String? _error;
  String _filterType = 'last_7days';

  FeedbackSummaryModel? get summary => _summary;
  List<FeedbackItemModel> get feedbacks => _feedbacks;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filterType => _filterType;

  Future<void> fetchInit() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get('/feedback');
      if (res.data is Map<String, dynamic>) {
        _summary = FeedbackSummaryModel.fromJson(
          res.data as Map<String, dynamic>,
        );
        _feedbacks = _summary!.feedbacks;
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to load feedbacks.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> filterFeedbacks({required String type, String? from, String? to}) async {
    _filterType = type;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/feedback/filter',
        queryParameters: {
          'type': type,
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      );
      if (res.data is List) {
        _feedbacks = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(FeedbackItemModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e, fallback: 'Failed to filter feedbacks.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchFeedbacks(String query) async {
    if (query.trim().isEmpty) {
      return filterFeedbacks(type: _filterType);
    }
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiClient.instance.dio.get(
        '/feedback/search',
        queryParameters: {'q': query.trim()},
      );
      if (res.data is List) {
        _feedbacks = (res.data as List)
            .whereType<Map<String, dynamic>>()
            .map(FeedbackItemModel.fromJson)
            .toList();
      }
    } catch (e) {
      _error = ApiClient.extractErrorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
