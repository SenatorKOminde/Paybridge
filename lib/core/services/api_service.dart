import 'dart:convert';
import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class ApiService {
  late Dio _dio;
  
  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl + AppConstants.apiVersion,
        connectTimeout: Duration(milliseconds: AppConstants.apiTimeout),
        receiveTimeout: Duration(milliseconds: AppConstants.apiTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add auth token if available
          // This will be implemented when we have token management
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) {
          // Handle common errors
          if (error.response?.statusCode == 401) {
            // Unauthorized - redirect to login
          } else if (error.response?.statusCode == 403) {
            // Forbidden
          } else if (error.response?.statusCode == 500) {
            // Server error
          }
          handler.next(error);
        },
      ),
    );
  }

  // Authentication endpoints
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String userType,
    String? companyName,
    String? companyAddress,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/register',
        data: {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
          'phone_number': phoneNumber,
          'user_type': userType,
          if (companyName != null) 'company_name': companyName,
          if (companyAddress != null) 'company_address': companyAddress,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/forgot-password',
        data: {'email': email},
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/reset-password',
        data: {
          'token': token,
          'new_password': newPassword,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> validateToken({required String token}) async {
    try {
      final response = await _dio.get(
        AppConstants.authEndpoint + '/validate',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> refreshToken({required String refreshToken}) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/refresh',
        data: {'refresh_token': refreshToken},
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> logout({required String token}) async {
    try {
      final response = await _dio.post(
        AppConstants.authEndpoint + '/logout',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // User endpoints
  Future<Map<String, dynamic>> getUser({required String userId}) async {
    try {
      final response = await _dio.get(
        '${AppConstants.usersEndpoint}/$userId',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? companyName,
    String? companyAddress,
    String? companyPhone,
    String? companyEmail,
    String? companyWebsite,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.usersEndpoint}/$userId',
        data: {
          if (firstName != null) 'first_name': firstName,
          if (lastName != null) 'last_name': lastName,
          if (phoneNumber != null) 'phone_number': phoneNumber,
          if (companyName != null) 'company_name': companyName,
          if (companyAddress != null) 'company_address': companyAddress,
          if (companyPhone != null) 'company_phone': companyPhone,
          if (companyEmail != null) 'company_email': companyEmail,
          if (companyWebsite != null) 'company_website': companyWebsite,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.usersEndpoint}/$userId/password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Invoice endpoints
  Future<Map<String, dynamic>> createInvoice({
    required String supplierId,
    required String invoiceNumber,
    required String description,
    required double amount,
    required String currency,
    required DateTime issueDate,
    required DateTime dueDate,
    String? category,
    String? subcategory,
    List<String>? tags,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.invoicesEndpoint,
        data: {
          'supplier_id': supplierId,
          'invoice_number': invoiceNumber,
          'description': description,
          'amount': amount,
          'currency': currency,
          'issue_date': issueDate.toIso8601String(),
          'due_date': dueDate.toIso8601String(),
          if (category != null) 'category': category,
          if (subcategory != null) 'subcategory': subcategory,
          if (tags != null) 'tags': tags,
          if (notes != null) 'notes': notes,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getInvoices({
    String? status,
    String? category,
    String? currency,
    double? minAmount,
    double? maxAmount,
    DateTime? fromDate,
    DateTime? toDate,
    List<String>? tags,
    bool? isOverdue,
    bool? isAvailable,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        if (status != null) 'status': status,
        if (category != null) 'category': category,
        if (currency != null) 'currency': currency,
        if (minAmount != null) 'min_amount': minAmount,
        if (maxAmount != null) 'max_amount': maxAmount,
        if (fromDate != null) 'from_date': fromDate.toIso8601String(),
        if (toDate != null) 'to_date': toDate.toIso8601String(),
        if (tags != null) 'tags': tags.join(','),
        if (isOverdue != null) 'is_overdue': isOverdue,
        if (isAvailable != null) 'is_available': isAvailable,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      };

      final response = await _dio.get(
        AppConstants.invoicesEndpoint,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getInvoice({required String invoiceId}) async {
    try {
      final response = await _dio.get(
        '${AppConstants.invoicesEndpoint}/$invoiceId',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> purchaseInvoice({
    required String invoiceId,
    required String financierId,
    required double purchaseAmount,
    required double discountRate,
    required String paymentMethod,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.invoicesEndpoint}/$invoiceId/purchase',
        data: {
          'financier_id': financierId,
          'purchase_amount': purchaseAmount,
          'discount_rate': discountRate,
          'payment_method': paymentMethod,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> updateInvoice({
    required String invoiceId,
    String? description,
    String? category,
    String? subcategory,
    List<String>? tags,
    String? notes,
  }) async {
    try {
      final response = await _dio.put(
        '${AppConstants.invoicesEndpoint}/$invoiceId',
        data: {
          if (description != null) 'description': description,
          if (category != null) 'category': category,
          if (subcategory != null) 'subcategory': subcategory,
          if (tags != null) 'tags': tags,
          if (notes != null) 'notes': notes,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> deleteInvoice({required String invoiceId}) async {
    try {
      final response = await _dio.delete(
        '${AppConstants.invoicesEndpoint}/$invoiceId',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Transaction endpoints
  Future<Map<String, dynamic>> createTransaction({
    required String type,
    required String fromUserId,
    required String toUserId,
    required double amount,
    required String currency,
    required String paymentMethod,
    String? invoiceId,
    String? reference,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.transactionsEndpoint,
        data: {
          'type': type,
          'from_user_id': fromUserId,
          'to_user_id': toUserId,
          'amount': amount,
          'currency': currency,
          'payment_method': paymentMethod,
          if (invoiceId != null) 'invoice_id': invoiceId,
          if (reference != null) 'reference': reference,
          if (description != null) 'description': description,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTransactions({
    String? type,
    String? status,
    String? paymentMethod,
    String? currency,
    double? minAmount,
    double? maxAmount,
    DateTime? fromDate,
    DateTime? toDate,
    String? userId,
    String? invoiceId,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        if (type != null) 'type': type,
        if (status != null) 'status': status,
        if (paymentMethod != null) 'payment_method': paymentMethod,
        if (currency != null) 'currency': currency,
        if (minAmount != null) 'min_amount': minAmount,
        if (maxAmount != null) 'max_amount': maxAmount,
        if (fromDate != null) 'from_date': fromDate.toIso8601String(),
        if (toDate != null) 'to_date': toDate.toIso8601String(),
        if (userId != null) 'user_id': userId,
        if (invoiceId != null) 'invoice_id': invoiceId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      };

      final response = await _dio.get(
        AppConstants.transactionsEndpoint,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTransaction({required String transactionId}) async {
    try {
      final response = await _dio.get(
        '${AppConstants.transactionsEndpoint}/$transactionId',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Payment endpoints
  Future<Map<String, dynamic>> initiatePayment({
    required String transactionId,
    required String paymentMethod,
    required Map<String, dynamic> paymentDetails,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.paymentsEndpoint}/initiate',
        data: {
          'transaction_id': transactionId,
          'payment_method': paymentMethod,
          'payment_details': paymentDetails,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> confirmPayment({
    required String paymentId,
    required String confirmationCode,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.paymentsEndpoint}/confirm',
        data: {
          'payment_id': paymentId,
          'confirmation_code': confirmationCode,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Insurance endpoints
  Future<Map<String, dynamic>> getInsurancePolicies({
    String? type,
    String? status,
    String? userId,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        if (type != null) 'type': type,
        if (status != null) 'status': status,
        if (userId != null) 'user_id': userId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
      };

      final response = await _dio.get(
        AppConstants.insuranceEndpoint,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> createInsurancePolicy({
    required String type,
    required String userId,
    required double premium,
    required String currency,
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, dynamic> coverage,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.insuranceEndpoint,
        data: {
          'type': type,
          'user_id': userId,
          'premium': premium,
          'currency': currency,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'coverage': coverage,
          if (description != null) 'description': description,
        },
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Statistics endpoints
  Future<Map<String, dynamic>> getInvoiceStatistics() async {
    try {
      final response = await _dio.get(
        '${AppConstants.invoicesEndpoint}/statistics',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> getTransactionStatistics() async {
    try {
      final response = await _dio.get(
        '${AppConstants.transactionsEndpoint}/statistics',
      );
      return response.data;
    } on DioException catch (e) {
      return _handleDioError(e);
    }
  }

  // Error handling
  Map<String, dynamic> _handleDioError(DioException error) {
    String message = 'An error occurred';
    int statusCode = 0;

    if (error.response != null) {
      statusCode = error.response!.statusCode ?? 0;
      final data = error.response!.data;
      
      if (data is Map<String, dynamic>) {
        message = data['message'] ?? 'Request failed';
      } else if (data is String) {
        message = data;
      }
    } else if (error.type == DioExceptionType.connectionTimeout) {
      message = 'Connection timeout';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      message = 'Receive timeout';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'Connection error';
    } else if (error.type == DioExceptionType.badResponse) {
      message = 'Bad response';
    } else if (error.type == DioExceptionType.cancel) {
      message = 'Request cancelled';
    }

    return {
      'success': false,
      'message': message,
      'status_code': statusCode,
      'error': error.toString(),
    };
  }

  // Set auth token for authenticated requests
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // Clear auth token
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}
