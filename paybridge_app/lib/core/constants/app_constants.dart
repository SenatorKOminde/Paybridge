class AppConstants {
  // App Information
  static const String appName = 'PayBridge';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Supply Chain Financing Platform for Africa';
  
  // API Configuration
  static const String baseUrl = 'https://api.paybridge.africa';
  static const String apiVersion = '/v1';
  static const int apiTimeout = 30000; // 30 seconds
  
  // API Endpoints
  static const String authEndpoint = '/auth';
  static const String usersEndpoint = '/users';
  static const String invoicesEndpoint = '/invoices';
  static const String transactionsEndpoint = '/transactions';
  static const String paymentsEndpoint = '/payments';
  static const String insuranceEndpoint = '/insurance';
  static const String loansEndpoint = '/loans';
  
  // Authentication
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey = 'user_data';
  
  // Local Storage Keys
  static const String themeKey = 'app_theme';
  static const String languageKey = 'app_language';
  static const String biometricKey = 'biometric_enabled';
  
  // Payment Methods
  static const List<String> supportedPaymentMethods = [
    'M-Pesa',
    'MTN MoMo',
    'Airtel Money',
    'Bank Transfer',
    'Digital Wallet',
  ];
  
  // User Types
  static const String userTypeSupplier = 'supplier';
  static const String userTypeFinancier = 'financier';
  static const String userTypeLogistics = 'logistics';
  static const String userTypeInsurer = 'insurer';
  
  // Invoice Status
  static const String invoiceStatusPending = 'pending';
  static const String invoiceStatusApproved = 'approved';
  static const String invoiceStatusPurchased = 'purchased';
  static const String invoiceStatusPaid = 'paid';
  static const String invoiceStatusOverdue = 'overdue';
  
  // Transaction Status
  static const String transactionStatusPending = 'pending';
  static const String transactionStatusCompleted = 'completed';
  static const String transactionStatusFailed = 'failed';
  static const String transactionStatusCancelled = 'cancelled';
  
  // Insurance Types
  static const String insuranceTypeGoodsInTransit = 'goods_in_transit';
  static const String insuranceTypeInvoiceDefault = 'invoice_default';
  
  // Validation Rules
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultRadius = 12.0;
  static const double defaultElevation = 4.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Error Messages
  static const String networkErrorMessage = 'Network error. Please check your connection.';
  static const String serverErrorMessage = 'Server error. Please try again later.';
  static const String unknownErrorMessage = 'An unknown error occurred.';
  static const String validationErrorMessage = 'Please check your input and try again.';
  
  // Success Messages
  static const String loginSuccessMessage = 'Login successful!';
  static const String registrationSuccessMessage = 'Registration successful!';
  static const String passwordResetMessage = 'Password reset email sent!';
  static const String profileUpdateMessage = 'Profile updated successfully!';
  
  // Currency
  static const String defaultCurrency = 'NGN';
  static const List<String> supportedCurrencies = [
    'NGN', // Nigerian Naira
    'GHS', // Ghanaian Cedi
    'KES', // Kenyan Shilling
    'UGX', // Ugandan Shilling
    'TZS', // Tanzanian Shilling
    'USD', // US Dollar
    'EUR', // Euro
  ];
}
