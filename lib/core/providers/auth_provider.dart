import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../../shared/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  User? _currentUser;
  String? _authToken;
  String? _refreshToken;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  bool _isBiometricEnabled = false;
  String? _errorMessage;

  // Getters
  User? get currentUser => _currentUser;
  String? get authToken => _authToken;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isBiometricEnabled => _isBiometricEnabled;
  String? get errorMessage => _errorMessage;

  // Initialize authentication state
  Future<void> initialize() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Check for stored tokens
      final storedToken = await _secureStorage.read(key: 'auth_token');
      final storedRefreshToken = await _secureStorage.read(key: 'refresh_token');
      final storedUser = await _localStorage.getUser();

      if (storedToken != null && storedUser != null) {
        _authToken = storedToken;
        _refreshToken = storedRefreshToken;
        _currentUser = storedUser;
        _isAuthenticated = true;
        
        // Validate token with server
        await _validateToken();
      }

      // Check biometric availability
      await _checkBiometricAvailability();
      
    } catch (e) {
      _errorMessage = 'Failed to initialize authentication: $e';
      await _clearAuthData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check biometric availability
  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      
      if (isAvailable && isDeviceSupported) {
        final biometrics = await _localAuth.getAvailableBiometrics();
        _isBiometricEnabled = biometrics.isNotEmpty;
      }
    } catch (e) {
      _isBiometricEnabled = false;
    }
  }

  // Login with email and password
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.login(email: email, password: password);
      
      if (response['success'] == true) {
        _authToken = response['data']['token'];
        _refreshToken = response['data']['refresh_token'];
        _currentUser = User.fromJson(response['data']['user']);
        _isAuthenticated = true;

        // Store tokens securely
        await _secureStorage.write(key: 'auth_token', value: _authToken);
        await _secureStorage.write(key: 'refresh_token', value: _refreshToken);
        await _localStorage.saveUser(_currentUser!);

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login with biometric
  Future<bool> loginWithBiometric() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access PayBridge',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (isAuthenticated) {
        // Retrieve stored user data
        final storedUser = await _localStorage.getUser();
        if (storedUser != null) {
          _currentUser = storedUser;
          _isAuthenticated = true;
          notifyListeners();
          return true;
        }
      }

      _errorMessage = 'Biometric authentication failed';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Biometric authentication failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Register new user
  Future<bool> register({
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
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        userType: userType,
        companyName: companyName,
        companyAddress: companyAddress,
      );

      if (response['success'] == true) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Forgot password
  Future<bool> forgotPassword(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.forgotPassword(email: email);

      if (response['success'] == true) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Password reset failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Password reset failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Reset password
  Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _apiService.resetPassword(
        token: token,
        newPassword: newPassword,
      );

      if (response['success'] == true) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Password reset failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Password reset failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile
  Future<bool> updateProfile({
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
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      if (_currentUser == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return false;
      }

      final response = await _apiService.updateProfile(
        userId: _currentUser!.id,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        companyName: companyName,
        companyAddress: companyAddress,
        companyPhone: companyPhone,
        companyEmail: companyEmail,
        companyWebsite: companyWebsite,
      );

      if (response['success'] == true) {
        _currentUser = User.fromJson(response['data']['user']);
        await _localStorage.saveUser(_currentUser!);
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Profile update failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Profile update failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      if (_currentUser == null) {
        _errorMessage = 'User not authenticated';
        notifyListeners();
        return false;
      }

      final response = await _apiService.changePassword(
        userId: _currentUser!.id,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (response['success'] == true) {
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Password change failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Password change failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Enable/disable biometric
  Future<bool> toggleBiometric(bool enable) async {
    try {
      if (enable) {
        final isAuthenticated = await _localAuth.authenticate(
          localizedReason: 'Enable biometric authentication',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );

        if (isAuthenticated) {
          _isBiometricEnabled = true;
          await _localStorage.setBiometricEnabled(true);
          notifyListeners();
          return true;
        }
        return false;
      } else {
        _isBiometricEnabled = false;
        await _localStorage.setBiometricEnabled(false);
        notifyListeners();
        return true;
      }
    } catch (e) {
      _errorMessage = 'Failed to toggle biometric: $e';
      notifyListeners();
      return false;
    }
  }

  // Validate token with server
  Future<bool> _validateToken() async {
    try {
      final response = await _apiService.validateToken(token: _authToken!);
      
      if (response['success'] == true) {
        return true;
      } else {
        // Token is invalid, try to refresh
        return await _refreshAuthToken();
      }
    } catch (e) {
      return await _refreshAuthToken();
    }
  }

  // Refresh authentication token
  Future<bool> _refreshAuthToken() async {
    try {
      if (_refreshToken == null) {
        return false;
      }

      final response = await _apiService.refreshToken(refreshToken: _refreshToken!);
      
      if (response['success'] == true) {
        _authToken = response['data']['token'];
        _refreshToken = response['data']['refresh_token'];
        
        await _secureStorage.write(key: 'auth_token', value: _authToken);
        await _secureStorage.write(key: 'refresh_token', value: _refreshToken);
        
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Call logout API if user is authenticated
      if (_isAuthenticated && _authToken != null) {
        try {
          await _apiService.logout(token: _authToken!);
        } catch (e) {
          // Ignore logout API errors
        }
      }

      await _clearAuthData();
      
    } catch (e) {
      _errorMessage = 'Logout failed: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear authentication data
  Future<void> _clearAuthData() async {
    _currentUser = null;
    _authToken = null;
    _refreshToken = null;
    _isAuthenticated = false;
    _errorMessage = null;

    await _secureStorage.delete(key: 'auth_token');
    await _secureStorage.delete(key: 'refresh_token');
    await _localStorage.clearUser();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Check if user can perform actions
  bool canPerformAction(String action) {
    if (!_isAuthenticated || _currentUser == null) {
      return false;
    }

    switch (action) {
      case 'create_invoice':
        return _currentUser!.isSupplier && _currentUser!.isVerified;
      case 'purchase_invoice':
        return _currentUser!.isFinancier && _currentUser!.isVerified;
      case 'request_loan':
        return (_currentUser!.isSupplier || _currentUser!.isLogistics) && _currentUser!.isVerified;
      case 'provide_insurance':
        return _currentUser!.isInsurer && _currentUser!.isVerified;
      default:
        return false;
    }
  }
}
