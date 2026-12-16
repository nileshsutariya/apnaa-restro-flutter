class UserModel {
  final String username;
  final String name;
  final String role;
  final String? photo;
  final String? designation;
  final String? phone;
  final String? email;
  final String scopeRaw;
  final int? tenantId;
  final int isActive;
  final String? subscriptionEnd;
  final List<String> planFeatures;

  const UserModel({
    required this.username,
    required this.name,
    required this.role,
    this.photo,
    this.designation,
    this.phone,
    this.email,
    required this.scopeRaw,
    this.tenantId,
    this.isActive = 1,
    this.subscriptionEnd,
    this.planFeatures = const [],
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  bool get isSubscriptionActive => isActive == 1;

  List<String> get scopes => scopeRaw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  bool hasScope(String scope) {
    if (isAdmin) return true;
    return scopes.contains(scope);
  }

  bool hasAnyScope(List<String> requiredScopes) {
    if (isAdmin) return true;
    return requiredScopes.any((s) => scopes.contains(s));
  }

  bool hasPlanFeature(String feature) {
    if (planFeatures.isEmpty) return true;
    return planFeatures.contains(feature);
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['planFeautures'] ?? json['planFeatures'];
    List<String> parsedFeatures = [];
    if (rawFeatures is List) {
      parsedFeatures = rawFeatures.map((e) => e.toString()).toList();
    }

    return UserModel(
      username: (json['username'] ?? '').toString(),
      name: (json['name'] ?? json['username'] ?? 'User').toString(),
      role: (json['role'] ?? 'user').toString(),
      photo: json['photo']?.toString(),
      designation: json['designation']?.toString(),
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
      scopeRaw: (json['scope'] ?? '').toString(),
      tenantId: json['tenant_id'] is int
          ? json['tenant_id'] as int
          : int.tryParse(json['tenant_id']?.toString() ?? ''),
      isActive: json['is_active'] is int
          ? json['is_active'] as int
          : int.tryParse(json['is_active']?.toString() ?? '1') ?? 1,
      subscriptionEnd: json['subscription_end']?.toString(),
      planFeatures: parsedFeatures,
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'name': name,
        'role': role,
        'photo': photo,
        'designation': designation,
        'phone': phone,
        'email': email,
        'scope': scopeRaw,
        'tenant_id': tenantId,
        'is_active': isActive,
        'subscription_end': subscriptionEnd,
        'planFeautures': planFeatures,
      };
}
