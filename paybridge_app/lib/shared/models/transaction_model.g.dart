// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Transaction _$TransactionFromJson(Map<String, dynamic> json) => Transaction(
      id: json['id'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      fromUserId: json['fromUserId'] as String,
      toUserId: json['toUserId'] as String,
      invoiceId: json['invoiceId'] as String?,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      paymentMethod: json['paymentMethod'] as String,
      reference: json['reference'] as String?,
      description: json['description'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      failureReason: json['failureReason'] as String?,
      retryCount: (json['retryCount'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      processedAt: json['processedAt'] == null
          ? null
          : DateTime.parse(json['processedAt'] as String),
      failedAt: json['failedAt'] == null
          ? null
          : DateTime.parse(json['failedAt'] as String),
      transactionHash: json['transactionHash'] as String?,
      externalTransactionId: json['externalTransactionId'] as String?,
      fees: (json['fees'] as num?)?.toDouble(),
      exchangeRate: (json['exchangeRate'] as num?)?.toDouble(),
      sourceCurrency: json['sourceCurrency'] as String?,
      targetCurrency: json['targetCurrency'] as String?,
    );

Map<String, dynamic> _$TransactionToJson(Transaction instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'status': instance.status,
      'fromUserId': instance.fromUserId,
      'toUserId': instance.toUserId,
      'invoiceId': instance.invoiceId,
      'amount': instance.amount,
      'currency': instance.currency,
      'paymentMethod': instance.paymentMethod,
      'reference': instance.reference,
      'description': instance.description,
      'metadata': instance.metadata,
      'failureReason': instance.failureReason,
      'retryCount': instance.retryCount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'processedAt': instance.processedAt?.toIso8601String(),
      'failedAt': instance.failedAt?.toIso8601String(),
      'transactionHash': instance.transactionHash,
      'externalTransactionId': instance.externalTransactionId,
      'fees': instance.fees,
      'exchangeRate': instance.exchangeRate,
      'sourceCurrency': instance.sourceCurrency,
      'targetCurrency': instance.targetCurrency,
    };
