import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'invoice_model.dart';

part 'transaction_model.g.dart';

@JsonSerializable()
class Transaction {
  final String id;
  final String type;
  final String status;
  final String fromUserId;
  final String toUserId;
  final String? invoiceId;
  final double amount;
  final String currency;
  final String paymentMethod;
  final String? reference;
  final String? description;
  final Map<String, dynamic>? metadata;
  final String? failureReason;
  final int? retryCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? processedAt;
  final DateTime? failedAt;
  final String? transactionHash;
  final String? externalTransactionId;
  final double? fees;
  final double? exchangeRate;
  final String? sourceCurrency;
  final String? targetCurrency;

  Transaction({
    required this.id,
    required this.type,
    required this.status,
    required this.fromUserId,
    required this.toUserId,
    this.invoiceId,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    this.reference,
    this.description,
    this.metadata,
    this.failureReason,
    this.retryCount,
    required this.createdAt,
    required this.updatedAt,
    this.processedAt,
    this.failedAt,
    this.transactionHash,
    this.externalTransactionId,
    this.fees,
    this.exchangeRate,
    this.sourceCurrency,
    this.targetCurrency,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => _$TransactionFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionToJson(this);

  // Computed properties
  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isCompleted => status == 'completed';
  bool get isFailed => status == 'failed';
  bool get isCancelled => status == 'cancelled';
  bool get isRefunded => status == 'refunded';
  
  bool get isInvoicePurchase => type == 'invoice_purchase';
  bool get isPayment => type == 'payment';
  bool get isRefund => type == 'refund';
  bool get isTransfer => type == 'transfer';
  bool get isWithdrawal => type == 'withdrawal';
  bool get isDeposit => type == 'deposit';
  
  double get netAmount => amount - (fees ?? 0.0);
  double get totalAmount => amount + (fees ?? 0.0);
  
  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing';
      case 'completed':
        return 'Completed';
      case 'failed':
        return 'Failed';
      case 'cancelled':
        return 'Cancelled';
      case 'refunded':
        return 'Refunded';
      default:
        return 'Unknown';
    }
  }

  String get typeLabel {
    switch (type) {
      case 'invoice_purchase':
        return 'Invoice Purchase';
      case 'payment':
        return 'Payment';
      case 'refund':
        return 'Refund';
      case 'transfer':
        return 'Transfer';
      case 'withdrawal':
        return 'Withdrawal';
      case 'deposit':
        return 'Deposit';
      default:
        return 'Unknown';
    }
  }

  // Copy with method
  Transaction copyWith({
    String? id,
    String? type,
    String? status,
    String? fromUserId,
    String? toUserId,
    String? invoiceId,
    double? amount,
    String? currency,
    String? paymentMethod,
    String? reference,
    String? description,
    Map<String, dynamic>? metadata,
    String? failureReason,
    int? retryCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? processedAt,
    DateTime? failedAt,
    String? transactionHash,
    String? externalTransactionId,
    double? fees,
    double? exchangeRate,
    String? sourceCurrency,
    String? targetCurrency,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      invoiceId: invoiceId ?? this.invoiceId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      reference: reference ?? this.reference,
      description: description ?? this.description,
      metadata: metadata ?? this.metadata,
      failureReason: failureReason ?? this.failureReason,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      processedAt: processedAt ?? this.processedAt,
      failedAt: failedAt ?? this.failedAt,
      transactionHash: transactionHash ?? this.transactionHash,
      externalTransactionId: externalTransactionId ?? this.externalTransactionId,
      fees: fees ?? this.fees,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      sourceCurrency: sourceCurrency ?? this.sourceCurrency,
      targetCurrency: targetCurrency ?? this.targetCurrency,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Transaction && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Transaction(id: $id, type: $type, amount: $amount, status: $status)';
  }
}

// Transaction type enum
enum TransactionType {
  invoicePurchase('invoice_purchase', 'Invoice Purchase'),
  payment('payment', 'Payment'),
  refund('refund', 'Refund'),
  transfer('transfer', 'Transfer'),
  withdrawal('withdrawal', 'Withdrawal'),
  deposit('deposit', 'Deposit');

  const TransactionType(this.value, this.label);
  final String value;
  final String label;

  static TransactionType fromString(String value) {
    return TransactionType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => TransactionType.payment,
    );
  }
}

// Transaction status enum
enum TransactionStatus {
  pending('pending', 'Pending'),
  processing('processing', 'Processing'),
  completed('completed', 'Completed'),
  failed('failed', 'Failed'),
  cancelled('cancelled', 'Cancelled'),
  refunded('refunded', 'Refunded');

  const TransactionStatus(this.value, this.label);
  final String value;
  final String label;

  static TransactionStatus fromString(String value) {
    return TransactionStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => TransactionStatus.pending,
    );
  }
}

// Payment method enum
enum PaymentMethod {
  mpesa('mpesa', 'M-Pesa', 'assets/icons/mpesa.png'),
  mtnMomo('mtn_momo', 'MTN MoMo', 'assets/icons/mtn_momo.png'),
  airtelMoney('airtel_money', 'Airtel Money', 'assets/icons/airtel_money.png'),
  bankTransfer('bank_transfer', 'Bank Transfer', 'assets/icons/bank_transfer.png'),
  digitalWallet('digital_wallet', 'Digital Wallet', 'assets/icons/digital_wallet.png'),
  card('card', 'Card Payment', 'assets/icons/card.png');

  const PaymentMethod(this.value, this.label, this.iconPath);
  final String value;
  final String label;
  final String iconPath;

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (method) => method.value == value,
      orElse: () => PaymentMethod.bankTransfer,
    );
  }
}

// Transaction filter options
class TransactionFilter {
  final String? type;
  final String? status;
  final String? paymentMethod;
  final String? currency;
  final double? minAmount;
  final double? maxAmount;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? userId;
  final String? invoiceId;

  TransactionFilter({
    this.type,
    this.status,
    this.paymentMethod,
    this.currency,
    this.minAmount,
    this.maxAmount,
    this.fromDate,
    this.toDate,
    this.userId,
    this.invoiceId,
  });

  Map<String, dynamic> toJson() {
    return {
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (currency != null) 'currency': currency,
      if (minAmount != null) 'min_amount': minAmount,
      if (maxAmount != null) 'max_amount': maxAmount,
      if (fromDate != null) 'from_date': fromDate!.toIso8601String(),
      if (toDate != null) 'to_date': toDate!.toIso8601String(),
      if (userId != null) 'user_id': userId,
      if (invoiceId != null) 'invoice_id': invoiceId,
    };
  }
}

// Transaction statistics
class TransactionStatistics {
  final int totalTransactions;
  final int pendingTransactions;
  final int completedTransactions;
  final int failedTransactions;
  final double totalAmount;
  final double totalFees;
  final double totalNetAmount;
  final Map<String, int> typeDistribution;
  final Map<String, int> statusDistribution;
  final Map<String, int> paymentMethodDistribution;
  final Map<String, double> currencyDistribution;

  TransactionStatistics({
    required this.totalTransactions,
    required this.pendingTransactions,
    required this.completedTransactions,
    required this.failedTransactions,
    required this.totalAmount,
    required this.totalFees,
    required this.totalNetAmount,
    required this.typeDistribution,
    required this.statusDistribution,
    required this.paymentMethodDistribution,
    required this.currencyDistribution,
  });

  double get successRate => totalTransactions > 0 ? completedTransactions / totalTransactions : 0.0;
  double get failureRate => totalTransactions > 0 ? failedTransactions / totalTransactions : 0.0;
  double get averageTransactionAmount => totalTransactions > 0 ? totalAmount / totalTransactions : 0.0;
  double get averageFees => totalTransactions > 0 ? totalFees / totalTransactions : 0.0;
}
