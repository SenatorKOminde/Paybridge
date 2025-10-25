import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String userType;
  final String? companyName;
  final String? companyAddress;
  final String? companyPhone;
  final String? companyEmail;
  final String? companyWebsite;
  final String? businessLicense;
  final String? taxId;
  final String? bankName;
  final String? bankAccountNumber;
  final String? bankRoutingNumber;
  final String? profileImage;
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycCompleted;
  final bool isActive;
  final List<String>? documents;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.userType,
    this.companyName,
    this.companyAddress,
    this.companyPhone,
    this.companyEmail,
    this.companyWebsite,
    this.businessLicense,
    this.taxId,
    this.bankName,
    this.bankAccountNumber,
    this.bankRoutingNumber,
    this.profileImage,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
    this.isKycCompleted = false,
    this.isActive = true,
    this.documents,
    this.metadata,
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  // Computed properties
  String get fullName => '$firstName $lastName';
  String get displayName => companyName ?? fullName;
  bool get isSupplier => userType == 'supplier';
  bool get isFinancier => userType == 'financier';
  bool get isLogistics => userType == 'logistics';
  bool get isInsurer => userType == 'insurer';
  bool get isVerified => isEmailVerified && isPhoneVerified && isKycCompleted;

  // Copy with method
  User copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? userType,
    String? companyName,
    String? companyAddress,
    String? companyPhone,
    String? companyEmail,
    String? companyWebsite,
    String? businessLicense,
    String? taxId,
    String? bankName,
    String? bankAccountNumber,
    String? bankRoutingNumber,
    String? profileImage,
    bool? isEmailVerified,
    bool? isPhoneVerified,
    bool? isKycCompleted,
    bool? isActive,
    List<String>? documents,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      userType: userType ?? this.userType,
      companyName: companyName ?? this.companyName,
      companyAddress: companyAddress ?? this.companyAddress,
      companyPhone: companyPhone ?? this.companyPhone,
      companyEmail: companyEmail ?? this.companyEmail,
      companyWebsite: companyWebsite ?? this.companyWebsite,
      businessLicense: businessLicense ?? this.businessLicense,
      taxId: taxId ?? this.taxId,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      bankRoutingNumber: bankRoutingNumber ?? this.bankRoutingNumber,
      profileImage: profileImage ?? this.profileImage,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isKycCompleted: isKycCompleted ?? this.isKycCompleted,
      isActive: isActive ?? this.isActive,
      documents: documents ?? this.documents,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'User(id: $id, email: $email, fullName: $fullName, userType: $userType)';
  }
}

// User types enum
enum UserType {
  supplier('supplier', 'Supplier'),
  financier('financier', 'Financier'),
  logistics('logistics', 'Logistics Provider'),
  insurer('insurer', 'Insurer');

  const UserType(this.value, this.label);
  final String value;
  final String label;

  static UserType fromString(String value) {
    return UserType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => UserType.supplier,
    );
  }
}

// KYC Status enum
enum KycStatus {
  notStarted('not_started', 'Not Started'),
  inProgress('in_progress', 'In Progress'),
  pending('pending', 'Pending Review'),
  approved('approved', 'Approved'),
  rejected('rejected', 'Rejected');

  const KycStatus(this.value, this.label);
  final String value;
  final String label;

  static KycStatus fromString(String value) {
    return KycStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => KycStatus.notStarted,
    );
  }
}

// User verification status
class UserVerificationStatus {
  final bool isEmailVerified;
  final bool isPhoneVerified;
  final bool isKycCompleted;
  final KycStatus kycStatus;
  final String? kycRejectionReason;

  UserVerificationStatus({
    required this.isEmailVerified,
    required this.isPhoneVerified,
    required this.isKycCompleted,
    required this.kycStatus,
    this.kycRejectionReason,
  });

  bool get isFullyVerified => isEmailVerified && isPhoneVerified && isKycCompleted;
  bool get canTrade => isEmailVerified && isPhoneVerified && kycStatus == KycStatus.approved;

  factory UserVerificationStatus.fromUser(User user) {
    return UserVerificationStatus(
      isEmailVerified: user.isEmailVerified,
      isPhoneVerified: user.isPhoneVerified,
      isKycCompleted: user.isKycCompleted,
      kycStatus: user.isKycCompleted ? KycStatus.approved : KycStatus.notStarted,
    );
  }
}
