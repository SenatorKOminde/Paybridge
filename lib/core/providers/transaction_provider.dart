import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../shared/models/transaction_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class TransactionProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  // State variables
  List<Transaction> _transactions = [];
  List<Transaction> _filteredTransactions = [];
  Transaction? _selectedTransaction;
  bool _isLoading = false;
  bool _isProcessing = false;
  bool _isUpdating = false;
  String? _error;
  TransactionFilter _currentFilter = TransactionFilter.all();
  TransactionStatistics? _statistics;
  List<PaymentMethod> _supportedPaymentMethods = [];

  // Getters
  List<Transaction> get transactions => _transactions;
  List<Transaction> get filteredTransactions => _filteredTransactions;
  Transaction? get selectedTransaction => _selectedTransaction;
  bool get isLoading => _isLoading;
  bool get isProcessing => _isProcessing;
  bool get isUpdating => _isUpdating;
  String? get error => _error;
  TransactionFilter get currentFilter => _currentFilter;
  TransactionStatistics? get statistics => _statistics;
  List<PaymentMethod> get supportedPaymentMethods => _supportedPaymentMethods;

  // Initialize provider
  Future<void> initialize() async {
    await loadCachedTransactions();
    await loadCachedStatistics();
    await loadSupportedPaymentMethods();
  }

  // Load cached transactions
  Future<void> loadCachedTransactions() async {
    try {
      final cachedTransactions = await _localStorage.getCachedData('transactions');
      if (cachedTransactions != null) {
        _transactions = List<Transaction>.from(cachedTransactions);
        _filteredTransactions = _transactions;
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Load cached statistics
  Future<void> loadCachedStatistics() async {
    try {
      final cachedStats = await _localStorage.getCachedData('transaction_statistics');
      if (cachedStats != null) {
        _statistics = TransactionStatistics.fromJson(cachedStats);
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Load supported payment methods
  Future<void> loadSupportedPaymentMethods() async {
    try {
      final cachedMethods = await _localStorage.getCachedData('payment_methods');
      if (cachedMethods != null) {
        _supportedPaymentMethods = List<PaymentMethod>.from(cachedMethods);
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Fetch user transactions
  Future<void> fetchUserTransactions({bool refresh = false}) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userTransactions = await _apiService.getUserTransactions();
      if (userTransactions != null) {
        _transactions = userTransactions;
        _filteredTransactions = _transactions;
        await _localStorage.setCachedData('transactions', userTransactions);
        notifyListeners();
      } else {
        _error = 'Failed to fetch transactions';
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to fetch transactions: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Process payment
  Future<bool> processPayment({
    required String invoiceId,
    required double amount,
    required String currency,
    required PaymentMethod paymentMethod,
    required String paymentReference,
    Map<String, dynamic>? paymentDetails,
    String? notes,
  }) async {
    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = await _apiService.processPayment(
        invoiceId: invoiceId,
        amount: amount,
        currency: currency,
        paymentMethod: paymentMethod,
        paymentReference: paymentReference,
        paymentDetails: paymentDetails,
        notes: notes,
      );

      if (transaction != null) {
        _transactions.insert(0, transaction);
        _filteredTransactions = _transactions;
        await _localStorage.setCachedData('transactions', _transactions);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to process payment';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Payment processing failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Create transaction
  Future<bool> createTransaction({
    required TransactionType type,
    required String description,
    required double amount,
    required String currency,
    required String senderId,
    required String recipientId,
    PaymentMethod? paymentMethod,
    Map<String, dynamic>? metadata,
    String? notes,
  }) async {
    _isProcessing = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = await _apiService.createTransaction(
        type: type,
        description: description,
        amount: amount,
        currency: currency,
        senderId: senderId,
        recipientId: recipientId,
        paymentMethod: paymentMethod,
        metadata: metadata,
        notes: notes,
      );

      _transactions.insert(0, transaction);
      _filteredTransactions = _transactions;
      await _localStorage.setCachedData('transactions', _transactions);
      notifyListeners();
      return true;
        } catch (e) {
      _error = 'Transaction creation failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Update transaction
  Future<bool> updateTransaction({
    required String transactionId,
    String? description,
    double? amount,
    String? currency,
    Map<String, dynamic>? metadata,
    String? notes,
  }) async {
    _isUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final updatedTransaction = await _apiService.updateTransaction(
        transactionId: transactionId,
        description: description,
        amount: amount,
        currency: currency,
        metadata: metadata,
        notes: notes,
      );

      if (updatedTransaction != null) {
        final index = _transactions.indexWhere((t) => t.id == transactionId);
        if (index != -1) {
          _transactions[index] = updatedTransaction;
          _filteredTransactions = _transactions;
          await _localStorage.setCachedData('transactions', _transactions);
          notifyListeners();
        }
        return true;
      } else {
        _error = 'Failed to update transaction';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Transaction update failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Get transaction by ID
  Future<Transaction?> getTransactionById(String transactionId) async {
    try {
      // Check cache first
      final cachedTransaction = _transactions.firstWhere(
        (t) => t.id == transactionId,
        orElse: () => Transaction.empty(),
      );

      if (cachedTransaction.id.isNotEmpty) {
        _selectedTransaction = cachedTransaction;
        notifyListeners();
        return cachedTransaction;
      }

      // Fetch from API
      final transaction = await _apiService.getTransactionById(transactionId);
      if (transaction != null) {
        _selectedTransaction = transaction;
        // Add to cache if not exists
        if (!_transactions.any((t) => t.id == transactionId)) {
          _transactions.add(transaction);
          await _localStorage.setCachedData('transactions', _transactions);
        }
        notifyListeners();
      }
      return transaction;
    } catch (e) {
      _error = 'Failed to get transaction: $e';
      notifyListeners();
      return null;
    }
  }

  // Apply filter to transactions
  void applyFilter(TransactionFilter filter) {
    _currentFilter = filter;
    _filteredTransactions = _transactions.where((transaction) {
      // Type filter
      if (filter.type != TransactionType.all && transaction.type != filter.type) {
        return false;
      }

      // Status filter
      if (filter.status != TransactionStatus.all && transaction.status != filter.status) {
        return false;
      }

      // Payment method filter
      if (filter.paymentMethod != PaymentMethod.all && transaction.paymentMethod != filter.paymentMethod) {
        return false;
      }

      // Amount range filter
      if (filter.minAmount != null && transaction.amount < filter.minAmount!) {
        return false;
      }
      if (filter.maxAmount != null && transaction.amount > filter.maxAmount!) {
        return false;
      }

      // Date range filter
      if (filter.startDate != null && transaction.createdAt.isBefore(filter.startDate!)) {
        return false;
      }
      if (filter.endDate != null && transaction.createdAt.isAfter(filter.endDate!)) {
        return false;
      }

      // Search query filter
      if (filter.searchQuery.isNotEmpty) {
        final query = filter.searchQuery.toLowerCase();
        return transaction.description.toLowerCase().contains(query) ||
               transaction.id.toLowerCase().contains(query) ||
               transaction.notes?.toLowerCase().contains(query) ?? false;
      }

      return true;
    }).toList();

    notifyListeners();
  }

  // Clear filter
  void clearFilter() {
    _currentFilter = TransactionFilter.all();
    _filteredTransactions = _transactions;
    notifyListeners();
  }

  // Search transactions
  void searchTransactions(String query) {
    if (query.isEmpty) {
      _filteredTransactions = _transactions;
    } else {
      final searchQuery = query.toLowerCase();
      _filteredTransactions = _transactions.where((transaction) {
        return transaction.description.toLowerCase().contains(searchQuery) ||
               transaction.id.toLowerCase().contains(searchQuery) ||
               transaction.notes?.toLowerCase().contains(searchQuery) ?? false;
      }).toList();
    }
    notifyListeners();
  }

  // Update transaction status
  Future<bool> updateTransactionStatus(String transactionId, TransactionStatus newStatus) async {
    try {
      final success = await _apiService.updateTransactionStatus(transactionId, newStatus);
      if (success) {
        final index = _transactions.indexWhere((t) => t.id == transactionId);
        if (index != -1) {
          _transactions[index] = _transactions[index].copyWith(status: newStatus);
          _filteredTransactions = _transactions;
          await _localStorage.setCachedData('transactions', _transactions);
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to update transaction status: $e';
      notifyListeners();
      return false;
    }
  }

  // Cancel transaction
  Future<bool> cancelTransaction(String transactionId, String reason) async {
    try {
      final success = await _apiService.cancelTransaction(transactionId, reason);
      if (success) {
        final index = _transactions.indexWhere((t) => t.id == transactionId);
        if (index != -1) {
          _transactions[index] = _transactions[index].copyWith(
            status: TransactionStatus.cancelled,
            notes: '${_transactions[index].notes ?? ''}\nCancelled: $reason',
          );
          _filteredTransactions = _transactions;
          await _localStorage.setCachedData('transactions', _transactions);
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to cancel transaction: $e';
      notifyListeners();
      return false;
    }
  }

  // Get transaction statistics
  Future<void> fetchTransactionStatistics() async {
    try {
      final stats = await _apiService.getTransactionStatistics();
      _statistics = stats;
      await _localStorage.setCachedData('transaction_statistics', stats.toJson());
      notifyListeners();
        } catch (e) {
      _error = 'Failed to fetch transaction statistics: $e';
      notifyListeners();
    }
  }

  // Get supported payment methods
  Future<void> fetchSupportedPaymentMethods() async {
    try {
      final methods = await _apiService.getSupportedPaymentMethods();
      if (methods != null) {
        _supportedPaymentMethods = methods;
        await _localStorage.setCachedData('payment_methods', methods);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to fetch payment methods: $e';
      notifyListeners();
    }
  }

  // Validate payment method
  bool isPaymentMethodSupported(PaymentMethod method) {
    return _supportedPaymentMethods.contains(method);
  }

  // Get transaction summary
  Map<String, dynamic> getTransactionSummary() {
    if (_transactions.isEmpty) {
      return {
        'totalTransactions': 0,
        'totalAmount': 0.0,
        'pendingAmount': 0.0,
        'completedAmount': 0.0,
        'failedAmount': 0.0,
      };
    }

    double totalAmount = 0.0;
    double pendingAmount = 0.0;
    double completedAmount = 0.0;
    double failedAmount = 0.0;

    for (final transaction in _transactions) {
      totalAmount += transaction.amount;
      
      switch (transaction.status) {
        case TransactionStatus.pending:
          pendingAmount += transaction.amount;
          break;
        case TransactionStatus.completed:
          completedAmount += transaction.amount;
          break;
        case TransactionStatus.failed:
          failedAmount += transaction.amount;
          break;
        default:
          break;
      }
    }

    return {
      'totalTransactions': _transactions.length,
      'totalAmount': totalAmount,
      'pendingAmount': pendingAmount,
      'completedAmount': completedAmount,
      'failedAmount': failedAmount,
    };
  }

  // Export transactions
  Future<String?> exportTransactions(ExportFormat format) async {
    try {
      final exportUrl = await _apiService.exportTransactions(format);
      return exportUrl;
    } catch (e) {
      _error = 'Failed to export transactions: $e';
      notifyListeners();
      return null;
    }
  }

  // Set selected transaction
  void setSelectedTransaction(Transaction? transaction) {
    _selectedTransaction = transaction;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh all data
  Future<void> refreshData() async {
    await Future.wait([
      fetchUserTransactions(refresh: true),
      fetchTransactionStatistics(),
      fetchSupportedPaymentMethods(),
    ]);
  }

  // Dispose
  @override
  void dispose() {
    super.dispose();
  }
}

// Export format enum
enum ExportFormat { pdf, excel, csv }
