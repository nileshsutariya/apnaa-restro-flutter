class CustomerModel {
  final String phone;
  final String name;
  final String? email;
  final String? birthDate;
  final String? gender;
  final bool isMember;
  final String? createdAt;

  const CustomerModel({
    required this.phone,
    required this.name,
    this.email,
    this.birthDate,
    this.gender,
    this.isMember = false,
    this.createdAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    final rawMember = json['is_member'];
    final member = rawMember == true ||
        rawMember == 1 ||
        rawMember?.toString() == '1';

    return CustomerModel(
      phone: (json['phone'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: json['email']?.toString(),
      birthDate: json['birth_date']?.toString(),
      gender: json['gender']?.toString(),
      isMember: member,
      createdAt: json['created_at']?.toString(),
    );
  }
}
