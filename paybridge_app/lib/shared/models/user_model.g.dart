// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      userType: json['userType'] as String,
      companyName: json['companyName'] as String?,
      companyAddress: json['companyAddress'] as String?,
      companyPhone: json['companyPhone'] as String?,
      companyEmail: json['companyEmail'] as String?,
      companyWebsite: json['companyWebsite'] as String?,
      businessLicense: json['businessLicense'] as String?,
      taxId: json['taxId'] as String?,
      bankName: json['bankName'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      bankRoutingNumber: json['bankRoutingNumber'] as String?,
      profileImage: json['profileImage'] as String?,
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
      isKycCompleted: json['isKycCompleted'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      documents: (json['documents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      lastLoginAt: json['lastLoginAt'] == null
          ? null
          : DateTime.parse(json['lastLoginAt'] as String),
    );

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'phoneNumber': instance.phoneNumber,
      'userType': instance.userType,
      'companyName': instance.companyName,
      'companyAddress': instance.companyAddress,
      'companyPhone': instance.companyPhone,
      'companyEmail': instance.companyEmail,
      'companyWebsite': instance.companyWebsite,
      'businessLicense': instance.businessLicense,
      'taxId': instance.taxId,
      'bankName': instance.bankName,
      'bankAccountNumber': instance.bankAccountNumber,
      'bankRoutingNumber': instance.bankRoutingNumber,
      'profileImage': instance.profileImage,
      'isEmailVerified': instance.isEmailVerified,
      'isPhoneVerified': instance.isPhoneVerified,
      'isKycCompleted': instance.isKycCompleted,
      'isActive': instance.isActive,
      'documents': instance.documents,
      'metadata': instance.metadata,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
    };
