import 'package:flutter/foundation.dart';

import '../../shared/models/user_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();

  // State variables
  User? _currentUser;
  List<User> _users = [];
  List<User> _filteredUsers = [];
  bool _isLoading = false;
  String? _error;
  bool _isProfileUpdating = false;
  bool _isSearching = false;

  // Getters
  User? get currentUser => _currentUser;
  List<User> get users => _users;
  List<User> get filteredUsers => _filteredUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isProfileUpdating => _isProfileUpdating;
  bool get isSearching => _isSearching;

  // Initialize provider
  Future<void> initialize() async {
    await loadCurrentUser();
    await loadCachedUsers();
  }

  // Load current user from local storage
  Future<void> loadCurrentUser() async {
    try {
      final userData = await _localStorage.getUser();
      if (userData != null) {
        _currentUser = userData;
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to load user data: $e';
      notifyListeners();
    }
  }

  // Load cached users
  Future<void> loadCachedUsers() async {
    try {
      final cachedUsers = await _localStorage.getCachedData('users');
      if (cachedUsers != null) {
        _users = List<User>.from(cachedUsers);
        _filteredUsers = _users;
        notifyListeners();
      }
    } catch (e) {
      // Ignore cache errors
    }
  }

  // Update current user profile
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    String? companyName,
    String? companyAddress,
    String? companyWebsite,
    String? companyRegistrationNumber,
    String? bankName,
    String? bankAccountNumber,
    String? bankRoutingNumber,
  }) async {
    if (_currentUser == null) return false;

    _isProfileUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await _apiService.updateUserProfile(
        userId: _currentUser!.id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        companyName: companyName,
        companyAddress: companyAddress,
        companyWebsite: companyWebsite,
        companyRegistrationNumber: companyRegistrationNumber,
        bankName: bankName,
        bankAccountNumber: bankAccountNumber,
        bankRoutingNumber: bankRoutingNumber,
      );

      if (updatedUser != null) {
        _currentUser = updatedUser;
        await _localStorage.saveUser(updatedUser);
        await _localStorage.setAppPreference('profile_updated', true);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to update profile';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Profile update failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isProfileUpdating = false;
      notifyListeners();
    }
  }

  // Update user avatar
  Future<bool> updateAvatar(String imagePath) async {
    if (_currentUser == null) return false;

    _isProfileUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await _apiService.updateUserAvatar(
        userId: _currentUser!.id,
        imagePath: imagePath,
      );

      if (updatedUser != null) {
        _currentUser = updatedUser;
        await _localStorage.saveUser(updatedUser);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to update avatar';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Avatar update failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isProfileUpdating = false;
      notifyListeners();
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (_currentUser == null) return false;

    if (newPassword != confirmPassword) {
      _error = 'New passwords do not match';
      notifyListeners();
      return false;
    }

    _isProfileUpdating = true;
    _error = null;
    notifyListeners();

    try {
      final success = await _apiService.changePassword(
        userId: _currentUser!.id,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (success) {
        await _localStorage.setAppPreference('password_changed', true);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to change password';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Password change failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isProfileUpdating = false;
      notifyListeners();
    }
  }

  // Enable/disable biometric authentication
  Future<bool> toggleBiometric(bool enabled) async {
    if (_currentUser == null) return false;

    try {
      final success = await _apiService.updateBiometricSettings(
        userId: _currentUser!.id,
        biometricEnabled: enabled,
      );

      if (success) {
        await _localStorage.setAppPreference('biometric_enabled', enabled);
        notifyListeners();
        return true;
      } else {
        _error = 'Failed to update biometric settings';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Biometric settings update failed: $e';
      notifyListeners();
      return false;
    }
  }

  // Search users
  Future<void> searchUsers(String query, {UserType? userType}) async {
    if (query.isEmpty) {
      _filteredUsers = _users;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final searchResults = await _apiService.searchUsers(
        query: query,
        userType: userType,
      );

      if (searchResults != null) {
        _filteredUsers = searchResults;
        // Cache search results
        await _localStorage.setCachedData('user_search_$query', searchResults);
      } else {
        _filteredUsers = [];
      }
    } catch (e) {
      _error = 'Search failed: $e';
      _filteredUsers = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // Get user by ID
  Future<User?> getUserById(String userId) async {
    try {
      // Check cache first
      final cachedUser = _users.firstWhere(
        (user) => user.id == userId,
        orElse: () => User.empty(),
      );

      if (cachedUser.id.isNotEmpty) {
        return cachedUser;
      }

      // Fetch from API
      final user = await _apiService.getUserById(userId);
      if (user != null) {
        // Add to cache
        _users.add(user);
        await _localStorage.setCachedData('users', _users);
        notifyListeners();
      }
      return user;
    } catch (e) {
      _error = 'Failed to get user: $e';
      notifyListeners();
      return null;
    }
  }

  // Get users by type
  Future<List<User>> getUsersByType(UserType userType) async {
    try {
      final users = await _apiService.getUsersByType(userType);
      if (users != null) {
        // Update cache
        _users.removeWhere((user) => user.userType == userType);
        _users.addAll(users);
        await _localStorage.setCachedData('users', _users);
        notifyListeners();
        return users;
      }
      return [];
    } catch (e) {
      _error = 'Failed to get users by type: $e';
      notifyListeners();
      return [];
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    if (_currentUser == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final refreshedUser = await _apiService.getUserById(_currentUser!.id);
      if (refreshedUser != null) {
        _currentUser = refreshedUser;
        await _localStorage.saveUser(refreshedUser);
        notifyListeners();
      }
    } catch (e) {
      _error = 'Failed to refresh user data: $e';
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear users
  void clearUsers() {
    _users.clear();
    _filteredUsers.clear();
    notifyListeners();
  }

  // Dispose
  @override
  void dispose() {
    super.dispose();
  }
}
