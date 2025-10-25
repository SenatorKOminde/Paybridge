// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Invoice _$InvoiceFromJson(Map<String, dynamic> json) => Invoice(
      id: json['id'] as String,
      supplierId: json['supplierId'] as String,
      buyerId: json['buyerId'] as String?,
      invoiceNumber: json['invoiceNumber'] as String,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      issueDate: DateTime.parse(json['issueDate'] as String),
      dueDate: DateTime.parse(json['dueDate'] as String),
      status: json['status'] as String,
      category: json['category'] as String?,
      subcategory: json['subcategory'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      documents: (json['documents'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      metadata: json['metadata'] as Map<String, dynamic>?,
      notes: json['notes'] as String?,
      rejectionReason: json['rejectionReason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      approvedAt: json['approvedAt'] == null
          ? null
          : DateTime.parse(json['approvedAt'] as String),
      purchasedAt: json['purchasedAt'] == null
          ? null
          : DateTime.parse(json['purchasedAt'] as String),
      paidAt: json['paidAt'] == null
          ? null
          : DateTime.parse(json['paidAt'] as String),
      purchasedBy: json['purchasedBy'] as String?,
      purchaseAmount: (json['purchaseAmount'] as num?)?.toDouble(),
      discountRate: (json['discountRate'] as num?)?.toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      paymentMethod: json['paymentMethod'] as String?,
      transactionId: json['transactionId'] as String?,
    );

Map<String, dynamic> _$InvoiceToJson(Invoice instance) => <String, dynamic>{
      'id': instance.id,
      'supplierId': instance.supplierId,
      'buyerId': instance.buyerId,
      'invoiceNumber': instance.invoiceNumber,
      'description': instance.description,
      'amount': instance.amount,
      'currency': instance.currency,
      'issueDate': instance.issueDate.toIso8601String(),
      'dueDate': instance.dueDate.toIso8601String(),
      'status': instance.status,
      'category': instance.category,
      'subcategory': instance.subcategory,
      'tags': instance.tags,
      'documents': instance.documents,
      'metadata': instance.metadata,
      'notes': instance.notes,
      'rejectionReason': instance.rejectionReason,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'approvedAt': instance.approvedAt?.toIso8601String(),
      'purchasedAt': instance.purchasedAt?.toIso8601String(),
      'paidAt': instance.paidAt?.toIso8601String(),
      'purchasedBy': instance.purchasedBy,
      'purchaseAmount': instance.purchaseAmount,
      'discountRate': instance.discountRate,
      'discountAmount': instance.discountAmount,
      'paymentMethod': instance.paymentMethod,
      'transactionId': instance.transactionId,
    };
