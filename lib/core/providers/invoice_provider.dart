import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../shared/models/invoice_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class InvoiceProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  // State variables
  List<Invoice> _invoices = [];
  List<Invoice> _filteredInvoices = [];
  List<Invoice> _marketplaceInvoices = [];
  Invoice? _selectedInvoice;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  String? _error;
  InvoiceFilter _currentFilter = InvoiceFilter.all();
  InvoiceStatistics? _statistics;

  // Getters
  List<Invoice> get invoices => _invoices;
  List<Invoice> get filteredInvoices => _filteredInvoices;
  List<Invoice> get marketplaceInvoices => _marketplaceInvoices;
  Invoice? get selectedInvoice => _selectedInvoice;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  String? get error => _error;
  InvoiceFilter get currentFilter => _currentFilter;
  InvoiceStatistics? get statistics => _statistics;

  // Initialize provider
  Future<void> initialize() async {
    await loadCachedInvoices();
    await loadCachedMarketplaceInvoices();
    await loadCachedStatistics();
  }

  // Load cached invoices
  Future<void> loadCachedInvoices() async {
    try {
      final cachedInvoices = await _localStorage.getCachedData('invoices');
      if (cachedInvoices != null) {
        _invoices = List<Invoice>.from(cachedInvoices);
        _filteredInvoices = _invoices;
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Load cached marketplace invoices
  Future<void> loadCachedMarketplaceInvoices() async {
    try {
      final cachedMarketplace = await _localStorage.getCachedData('marketplace_invoices');
      if (cachedMarketplace != null) {
        _marketplaceInvoices = List<Invoice>.from(cachedMarketplace);
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Load cached statistics
  Future<void> loadCachedStatistics() async {
    try {
      final cachedStats = await _localStorage.getCachedData('invoice_statistics');
      if (cachedStats != null) {
        _statistics = InvoiceStatistics.fromJson(cachedStats);
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Fetch user invoices
  Future<void> fetchUserInvoices({bool refresh = false}) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final userInvoices = await _apiService.getUserInvoices();
      if (userInvoices != null) {
        _invoices = userInvoices;
        _filteredInvoices = _invoices;
        await _localStorage.setCachedData('invoices', userInvoices);
        notifyListeners();
      } else {
        _error = 'Failed to fetch invoices';
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to fetch invoices: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch marketplace invoices
  Future<void> fetchMarketplaceInvoices({bool refresh = false}) async {
    if (_isLoading && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final marketplaceInvoices = await _apiService.getInvoiceMarketplace();
      if (marketplaceInvoices != null) {
        _marketplaceInvoices = marketplaceInvoices;
        await _localStorage.setCachedData('marketplace_invoices', marketplaceInvoices);
        notifyListeners();
      } else {
        _error = 'Failed to fetch marketplace invoices';
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to fetch marketplace invoices: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new invoice
  Future<bool> createInvoice({
    required String invoiceNumber,
    required String customerName,
    required String customerEmail,
    required double amount,
    required String currency,
    required DateTime dueDate,
    required String description,
    required InvoiceCategory category,
    List<String>? documentUrls,
    Map<String, dynamic>? additionalData,
  }) async {
    _isCreating = true;
    _error = null;
    notifyListeners();

    try {
      final newInvoice = await _apiService.createInvoice(
        invoiceNumber: invoiceNumber,
        customerName: customerName,
        customerEmail: customerEmail,
        amount: amount,
        currency: currency,
        dueDate: dueDate,
        description: description,
        category: category,
        documentUrls: documentUrls,
        additionalData: additionalData,
      );

      _invoices.insert(0, newInvoice);
      _filteredInvoices = _invoices;
      await _localStorage.setCachedData('invoices', _invoices);
      notifyListeners();
      return true;
        } catch (e) {
      _error = 'Invoice creation failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  // Update invoice
  Future<bool> updateInvoice({
    required String invoiceId,
    String? invoiceNumber,
    String? customerName,
    String? customerEmail,
    double? amount,
    String? currency,
    DateTime? dueDate,
    String? description,
    InvoiceCategory? category,
    List<String>? documentUrls,
    Map<String, dynamic>? additionalData,
  }) async {
    _isUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final updatedInvoice = await _apiService.updateInvoice(
        invoiceId: invoiceId,
        invoiceNumber: invoiceNumber,
        customerName: customerName,
        customerEmail: customerEmail,
        amount: amount,
        currency: currency,
        dueDate: dueDate,
        description: description,
        category: category,
        documentUrls: documentUrls,
        additionalData: additionalData,
      );

      final index = _invoices.indexWhere((inv) => inv.id == invoiceId);
      if (index != -1) {
        _invoices[index] = updatedInvoice;
        _filteredInvoices = _invoices;
        await _localStorage.setCachedData('invoices', _invoices);
        notifyListeners();
      }
      return true;
        } catch (e) {
      _error = 'Invoice update failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Delete invoice
  Future<bool> deleteInvoice(String invoiceId) async {
    _isDeleting = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _apiService.deleteInvoice(invoiceId);
      if (success) {
        _invoices.removeWhere((inv) => inv.id == invoiceId);
        _filteredInvoices = _invoices;
        await _localStorage.setCachedData('invoices', _invoices);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to delete invoice';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Invoice deletion failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  // Get invoice by ID
  Future<Invoice?> getInvoiceById(String invoiceId) async {
    try {
      // Check cache first
      final cachedInvoice = _invoices.firstWhere(
        (inv) => inv.id == invoiceId,
        orElse: () => Invoice.empty(),
      );

      if (cachedInvoice.id.isNotEmpty) {
        _selectedInvoice = cachedInvoice;
        notifyListeners();
        return cachedInvoice;
      }

      // Fetch from API
      final invoice = await _apiService.getInvoiceById(invoiceId);
      if (invoice != null) {
        _selectedInvoice = invoice;
        // Add to cache if not exists
        if (!_invoices.any((inv) => inv.id == invoiceId)) {
          _invoices.add(invoice);
          await _localStorage.setCachedData('invoices', _invoices);
        }
        notifyListeners();
      }
      return invoice;
    } catch (e) {
      _error = 'Failed to get invoice: $e';
      notifyListeners();
      return null;
    }
  }

  // Apply filter to invoices
  void applyFilter(InvoiceFilter filter) {
    _currentFilter = filter;
    _filteredInvoices = _invoices.where((invoice) {
      // Status filter
      if (filter.status != InvoiceStatus.all && invoice.status != filter.status) {
        return false;
      }

      // Category filter
      if (filter.category != InvoiceCategory.all && invoice.category != filter.category) {
        return false;
      }

      // Amount range filter
      if (filter.minAmount != null && invoice.amount < filter.minAmount!) {
        return false;
      }
      if (filter.maxAmount != null && invoice.amount > filter.maxAmount!) {
        return false;
      }

      // Date range filter
      if (filter.startDate != null && invoice.dueDate.isBefore(filter.startDate!)) {
        return false;
      }
      if (filter.endDate != null && invoice.dueDate.isAfter(filter.endDate!)) {
        return false;
      }

      // Search query filter
      if (filter.searchQuery.isNotEmpty) {
        final query = filter.searchQuery.toLowerCase();
        return invoice.invoiceNumber.toLowerCase().contains(query) ||
               invoice.customerName.toLowerCase().contains(query) ||
               invoice.description.toLowerCase().contains(query);
      }

      return true;
    }).toList();

    notifyListeners();
  }

  // Clear filter
  void clearFilter() {
    _currentFilter = InvoiceFilter.all();
    _filteredInvoices = _invoices;
    notifyListeners();
  }

  // Search invoices
  void searchInvoices(String query) {
    if (query.isEmpty) {
      _filteredInvoices = _invoices;
    } else {
      final searchQuery = query.toLowerCase();
      _filteredInvoices = _invoices.where((invoice) {
        return invoice.invoiceNumber.toLowerCase().contains(searchQuery) ||
               invoice.customerName.toLowerCase().contains(searchQuery) ||
               invoice.description.toLowerCase().contains(searchQuery);
      }).toList();
    }
    notifyListeners();
  }

  // Update invoice status
  Future<bool> updateInvoiceStatus(String invoiceId, InvoiceStatus newStatus) async {
    try {
      final success = await _apiService.updateInvoiceStatus(invoiceId, newStatus);
      if (success) {
        final index = _invoices.indexWhere((inv) => inv.id == invoiceId);
        if (index != -1) {
          _invoices[index] = _invoices[index].copyWith(status: newStatus);
          _filteredInvoices = _invoices;
          await _localStorage.setCachedData('invoices', _invoices);
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Failed to update invoice status: $e';
      notifyListeners();
      return false;
    }
  }

  // Get invoice statistics
  Future<void> fetchInvoiceStatistics() async {
    try {
      final stats = await _apiService.getInvoiceStatistics();
      _statistics = stats;
      await _localStorage.setCachedData('invoice_statistics', stats.toJson());
      notifyListeners();
        } catch (e) {
      _error = 'Failed to fetch invoice statistics: $e';
      notifyListeners();
    }
  }

  // Export invoices
  Future<String?> exportInvoices(ExportFormat format) async {
    try {
      final exportUrl = await _apiService.exportInvoices(format);
      return exportUrl;
    } catch (e) {
      _error = 'Failed to export invoices: $e';
      notifyListeners();
      return null;
    }
  }

  // Set selected invoice
  void setSelectedInvoice(Invoice? invoice) {
    _selectedInvoice = invoice;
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
      fetchUserInvoices(refresh: true),
      fetchMarketplaceInvoices(refresh: true),
      fetchInvoiceStatistics(),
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
