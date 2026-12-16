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

class FeedbackItemModel {
  final int id;
  final String? invoiceId;
  final String? date;
  final String? phone;
  final String? name;
  final double averageRating;
  final double foodQualityRating;
  final double serviceRating;
  final double staffBehaviorRating;
  final double ambianceRating;
  final double recommendRating;
  final String? remarks;

  const FeedbackItemModel({
    required this.id,
    this.invoiceId,
    this.date,
    this.phone,
    this.name,
    required this.averageRating,
    this.foodQualityRating = 0,
    this.serviceRating = 0,
    this.staffBehaviorRating = 0,
    this.ambianceRating = 0,
    this.recommendRating = 0,
    this.remarks,
  });

  factory FeedbackItemModel.fromJson(Map<String, dynamic> json) {
    return FeedbackItemModel(
      id: _toInt(json['id']),
      invoiceId: json['invoice_id']?.toString(),
      date: json['date']?.toString(),
      phone: json['phone']?.toString(),
      name: json['name']?.toString(),
      averageRating: _toDouble(json['average_rating']),
      foodQualityRating: _toDouble(json['food_quality_rating']),
      serviceRating: _toDouble(json['service_rating']),
      staffBehaviorRating: _toDouble(json['staff_behavior_rating']),
      ambianceRating: _toDouble(json['ambiance_rating']),
      recommendRating: _toDouble(json['recommend_rating']),
      remarks: json['remarks']?.toString(),
    );
  }
}

class FeedbackSummaryModel {
  final int loved;
  final int good;
  final int average;
  final int bad;
  final int worst;
  final double averageRating;
  final double foodRating;
  final double staffRating;
  final double ambianceRating;
  final double serviceRating;
  final double recommendRating;
  final List<FeedbackItemModel> feedbacks;

  const FeedbackSummaryModel({
    this.loved = 0,
    this.good = 0,
    this.average = 0,
    this.bad = 0,
    this.worst = 0,
    this.averageRating = 0,
    this.foodRating = 0,
    this.staffRating = 0,
    this.ambianceRating = 0,
    this.serviceRating = 0,
    this.recommendRating = 0,
    this.feedbacks = const [],
  });

  int get totalCount => loved + good + average + bad + worst;

  factory FeedbackSummaryModel.fromJson(Map<String, dynamic> json) {
    final counts = (json['overallFeedbackCounting'] as Map<String, dynamic>?) ?? {};
    final list = (json['feedbacks'] as List?) ?? [];

    return FeedbackSummaryModel(
      loved: _toInt(counts['loved']),
      good: _toInt(counts['good']),
      average: _toInt(counts['average']),
      bad: _toInt(counts['bad']),
      worst: _toInt(counts['worst']),
      averageRating: _toDouble(json['averageRating']),
      foodRating: _toDouble(json['foodRating']),
      staffRating: _toDouble(json['staffRating']),
      ambianceRating: _toDouble(json['ambianceRating']),
      serviceRating: _toDouble(json['serviceRating']),
      recommendRating: _toDouble(json['recommendRating']),
      feedbacks: list
          .whereType<Map<String, dynamic>>()
          .map(FeedbackItemModel.fromJson)
          .toList(),
    );
  }
}
