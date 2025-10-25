import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'invoice_model.g.dart';

@JsonSerializable()
class Invoice {
  final String id;
  final String supplierId;
  final String? buyerId;
  final String invoiceNumber;
  final String description;
  final double amount;
  final String currency;
  final DateTime issueDate;
  final DateTime dueDate;
  final String status;
  final String? category;
  final String? subcategory;
  final List<String>? tags;
  final List<String>? documents;
  final Map<String, dynamic>? metadata;
  final String? notes;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? approvedAt;
  final DateTime? purchasedAt;
  final DateTime? paidAt;
  final String? purchasedBy;
  final double? purchaseAmount;
  final double? discountRate;
  final double? discountAmount;
  final String? paymentMethod;
  final String? transactionId;

  Invoice({
    required this.id,
    required this.supplierId,
    this.buyerId,
    required this.invoiceNumber,
    required this.description,
    required this.amount,
    required this.currency,
    required this.issueDate,
    required this.dueDate,
    required this.status,
    this.category,
    this.subcategory,
    this.tags,
    this.documents,
    this.metadata,
    this.notes,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
    this.approvedAt,
    this.purchasedAt,
    this.paidAt,
    this.purchasedBy,
    this.purchaseAmount,
    this.discountRate,
    this.discountAmount,
    this.paymentMethod,
    this.transactionId,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) => _$InvoiceFromJson(json);
  Map<String, dynamic> toJson() => _$InvoiceToJson(this);

  // Computed properties
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isPurchased => status == 'purchased';
  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue' || (dueDate.isBefore(DateTime.now()) && !isPaid);
  bool get isAvailable => isApproved && !isPurchased;
  bool get isExpired => dueDate.isBefore(DateTime.now());
  
  int get daysUntilDue => dueDate.difference(DateTime.now()).inDays;
  int get daysOverdue => isOverdue ? DateTime.now().difference(dueDate).inDays : 0;
  
  double get discountPercentage => discountRate ?? 0.0;
  double get finalAmount => purchaseAmount ?? amount;
  double get totalDiscount => discountAmount ?? (amount * (discountRate ?? 0.0) / 100);
  
  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Pending Review';
      case 'approved':
        return 'Approved';
      case 'purchased':
        return 'Purchased';
      case 'paid':
        return 'Paid';
      case 'overdue':
        return 'Overdue';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }

  // Copy with method
  Invoice copyWith({
    String? id,
    String? supplierId,
    String? buyerId,
    String? invoiceNumber,
    String? description,
    double? amount,
    String? currency,
    DateTime? issueDate,
    DateTime? dueDate,
    String? status,
    String? category,
    String? subcategory,
    List<String>? tags,
    List<String>? documents,
    Map<String, dynamic>? metadata,
    String? notes,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? approvedAt,
    DateTime? purchasedAt,
    DateTime? paidAt,
    String? purchasedBy,
    double? purchaseAmount,
    double? discountRate,
    double? discountAmount,
    String? paymentMethod,
    String? transactionId,
  }) {
    return Invoice(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      buyerId: buyerId ?? this.buyerId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      tags: tags ?? this.tags,
      documents: documents ?? this.documents,
      metadata: metadata ?? this.metadata,
      notes: notes ?? this.notes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      approvedAt: approvedAt ?? this.approvedAt,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      paidAt: paidAt ?? this.paidAt,
      purchasedBy: purchasedBy ?? this.purchasedBy,
      purchaseAmount: purchaseAmount ?? this.purchaseAmount,
      discountRate: discountRate ?? this.discountRate,
      discountAmount: discountAmount ?? this.discountAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Invoice && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Invoice(id: $id, invoiceNumber: $invoiceNumber, amount: $amount, status: $status)';
  }
}

// Invoice status enum
enum InvoiceStatus {
  pending('pending', 'Pending Review'),
  approved('approved', 'Approved'),
  purchased('purchased', 'Purchased'),
  paid('paid', 'Paid'),
  overdue('overdue', 'Overdue'),
  rejected('rejected', 'Rejected'),
  cancelled('cancelled', 'Cancelled');

  const InvoiceStatus(this.value, this.label);
  final String value;
  final String label;

  static InvoiceStatus fromString(String value) {
    return InvoiceStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => InvoiceStatus.pending,
    );
  }
}

// Invoice category enum
enum InvoiceCategory {
  goods('goods', 'Goods'),
  services('services', 'Services'),
  logistics('logistics', 'Logistics'),
  insurance('insurance', 'Insurance'),
  other('other', 'Other');

  const InvoiceCategory(this.value, this.label);
  final String value;
  final String label;

  static InvoiceCategory fromString(String value) {
    return InvoiceCategory.values.firstWhere(
      (category) => category.value == value,
      orElse: () => InvoiceCategory.other,
    );
  }
}

// Invoice filter options
class InvoiceFilter {
  final String? status;
  final String? category;
  final String? currency;
  final double? minAmount;
  final double? maxAmount;
  final DateTime? fromDate;
  final DateTime? toDate;
  final List<String>? tags;
  final bool? isOverdue;
  final bool? isAvailable;

  InvoiceFilter({
    this.status,
    this.category,
    this.currency,
    this.minAmount,
    this.maxAmount,
    this.fromDate,
    this.toDate,
    this.tags,
    this.isOverdue,
    this.isAvailable,
  });

  Map<String, dynamic> toJson() {
    return {
      if (status != null) 'status': status,
      if (category != null) 'category': category,
      if (currency != null) 'currency': currency,
      if (minAmount != null) 'min_amount': minAmount,
      if (maxAmount != null) 'max_amount': maxAmount,
      if (fromDate != null) 'from_date': fromDate!.toIso8601String(),
      if (toDate != null) 'to_date': toDate!.toIso8601String(),
      if (tags != null) 'tags': tags,
      if (isOverdue != null) 'is_overdue': isOverdue,
      if (isAvailable != null) 'is_available': isAvailable,
    };
  }
}

// Invoice statistics
class InvoiceStatistics {
  final int totalInvoices;
  final int pendingInvoices;
  final int approvedInvoices;
  final int purchasedInvoices;
  final int paidInvoices;
  final int overdueInvoices;
  final double totalAmount;
  final double totalPurchasedAmount;
  final double totalPaidAmount;
  final double averageDiscountRate;
  final Map<String, int> categoryDistribution;
  final Map<String, double> currencyDistribution;

  InvoiceStatistics({
    required this.totalInvoices,
    required this.pendingInvoices,
    required this.approvedInvoices,
    required this.purchasedInvoices,
    required this.paidInvoices,
    required this.overdueInvoices,
    required this.totalAmount,
    required this.totalPurchasedAmount,
    required this.totalPaidAmount,
    required this.averageDiscountRate,
    required this.categoryDistribution,
    required this.currencyDistribution,
  });

  double get approvalRate => totalInvoices > 0 ? approvedInvoices / totalInvoices : 0.0;
  double get purchaseRate => approvedInvoices > 0 ? purchasedInvoices / approvedInvoices : 0.0;
  double get paymentRate => purchasedInvoices > 0 ? paidInvoices / purchasedInvoices : 0.0;
  double get overdueRate => totalInvoices > 0 ? overdueInvoices / totalInvoices : 0.0;
}
