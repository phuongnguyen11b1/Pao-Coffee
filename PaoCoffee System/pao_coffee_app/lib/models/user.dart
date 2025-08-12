class UserModel {
  final int? userID;
  final String phone;
  final String password;
  final String fullName;
  final String role;
  final DateTime? createdAt;
  final bool? isActive;
  final DateTime? birthDate;
  final String? gender;

  UserModel({
    this.userID,
    required this.phone,
    required this.password,
    required this.fullName,
    required this.role,
    this.createdAt,
    this.isActive,
    this.birthDate,
    this.gender,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userID: json['userID'] ?? json['UserID'],
      phone: json['phone'] ?? json['Phone'],
      password: json['password'] ?? json['Password'],
      fullName: json['fullName'] ?? json['FullName'],
      role: json['role'] ?? json['Role'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] ?? json['CreatedAt'])
          : null,
      isActive: json['isActive'] ?? true,
      birthDate: json['birthDate'] != null && json['birthDate'] != 'NULL'
          ? DateTime.tryParse(json['birthDate'] ?? json['BirthDate'] ?? '')
          : null,
      gender: json['gender'] ?? json['Gender'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
      'fullName': fullName,
      'role': role,
      'birthDate': birthDate?.toIso8601String(),
      'gender': gender,
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    int? userID,
    String? phone,
    String? password,
    String? fullName,
    String? role,
    DateTime? createdAt,
    bool? isActive,
    DateTime? birthDate,
    String? gender,
  }) {
    return UserModel(
      userID: userID ?? this.userID,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
    );
  }
}
