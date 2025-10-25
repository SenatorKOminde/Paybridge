import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../shared/models/user_model.dart';

class LocalStorageService {
  static const String _userBoxName = 'user_box';
  static const String _preferencesBoxName = 'preferences_box';
  static const String _cacheBoxName = 'cache_box';
  
  static late Box _userBox;
  static late Box _preferencesBox;
  static late Box _cacheBox;
  static late SharedPreferences _preferences;

  // Initialize the service
  static Future<void> init() async {
    // Initialize Hive boxes
    _userBox = await Hive.openBox(_userBoxName);
    _preferencesBox = await Hive.openBox(_preferencesBoxName);
    _cacheBox = await Hive.openBox(_cacheBoxName);
    
    // Initialize SharedPreferences
    _preferences = await SharedPreferences.getInstance();
  }

  // User data management
  static Future<void> saveUser(User user) async {
    try {
      await _userBox.put('current_user', user.toJson());
    } catch (e) {
      print('Error saving user: $e');
    }
  }

  static User? getUser() {
    try {
      final userData = _userBox.get('current_user');
      if (userData != null) {
        return User.fromJson(Map<String, dynamic>.from(userData));
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  static Future<void> updateUser(User user) async {
    try {
      await saveUser(user);
    } catch (e) {
      print('Error updating user: $e');
    }
  }

  static Future<void> clearUser() async {
    try {
      await _userBox.delete('current_user');
    } catch (e) {
      print('Error clearing user: $e');
    }
  }

  // User preferences
  static Future<void> setThemeMode(String themeMode) async {
    try {
      await _preferences.setString('theme_mode', themeMode);
    } catch (e) {
      print('Error setting theme mode: $e');
    }
  }

  static String getThemeMode() {
    try {
      return _preferences.getString('theme_mode') ?? 'system';
    } catch (e) {
      print('Error getting theme mode: $e');
      return 'system';
    }
  }

  static Future<void> setLanguage(String language) async {
    try {
      await _preferences.setString('language', language);
    } catch (e) {
      print('Error setting language: $e');
    }
  }

  static String getLanguage() {
    try {
      return _preferences.getString('language') ?? 'en';
    } catch (e) {
      print('Error getting language: $e');
      return 'en';
    }
  }

  static Future<void> setBiometricEnabled(bool enabled) async {
    try {
      await _preferences.setBool('biometric_enabled', enabled);
    } catch (e) {
      print('Error setting biometric enabled: $e');
    }
  }

  static bool getBiometricEnabled() {
    try {
      return _preferences.getBool('biometric_enabled') ?? false;
    } catch (e) {
      print('Error getting biometric enabled: $e');
      return false;
    }
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      await _preferences.setBool('notifications_enabled', enabled);
    } catch (e) {
      print('Error setting notifications enabled: $e');
    }
  }

  static bool getNotificationsEnabled() {
    try {
      return _preferences.getBool('notifications_enabled') ?? true;
    } catch (e) {
      print('Error getting notifications enabled: $e');
      return true;
    }
  }

  // App preferences
  static Future<void> setFirstLaunch(bool isFirstLaunch) async {
    try {
      await _preferences.setBool('first_launch', isFirstLaunch);
    } catch (e) {
      print('Error setting first launch: $e');
    }
  }

  static bool getFirstLaunch() {
    try {
      return _preferences.getBool('first_launch') ?? true;
    } catch (e) {
      print('Error getting first launch: $e');
      return true;
    }
  }

  static Future<void> setOnboardingCompleted(bool completed) async {
    try {
      await _preferences.setBool('onboarding_completed', completed);
    } catch (e) {
      print('Error setting onboarding completed: $e');
    }
  }

  static bool getOnboardingCompleted() {
    try {
      return _preferences.getBool('onboarding_completed') ?? false;
    } catch (e) {
      print('Error getting onboarding completed: $e');
      return false;
    }
  }

  // Cache management
  static Future<void> cacheData(String key, dynamic data, {Duration? expiry}) async {
    try {
      final cacheEntry = {
        'data': data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'expiry': expiry?.inMilliseconds,
      };
      await _cacheBox.put(key, cacheEntry);
    } catch (e) {
      print('Error caching data: $e');
    }
  }

  static dynamic getCachedData(String key) {
    try {
      final cacheEntry = _cacheBox.get(key);
      if (cacheEntry != null) {
        final timestamp = cacheEntry['timestamp'] as int;
        final expiry = cacheEntry['expiry'] as int?;
        
        if (expiry != null) {
          final expiryTime = DateTime.fromMillisecondsSinceEpoch(timestamp + expiry);
          if (DateTime.now().isAfter(expiryTime)) {
            // Data expired, remove it
            _cacheBox.delete(key);
            return null;
          }
        }
        
        return cacheEntry['data'];
      }
      return null;
    } catch (e) {
      print('Error getting cached data: $e');
      return null;
    }
  }

  static Future<void> clearCache() async {
    try {
      await _cacheBox.clear();
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  static Future<void> removeCachedData(String key) async {
    try {
      await _cacheBox.delete(key);
    } catch (e) {
      print('Error removing cached data: $e');
    }
  }

  // Search history
  static Future<void> addSearchHistory(String query) async {
    try {
      final history = getSearchHistory();
      if (!history.contains(query)) {
        history.insert(0, query);
        // Keep only last 10 searches
        if (history.length > 10) {
          history.removeRange(10, history.length);
        }
        await _preferences.setStringList('search_history', history);
      }
    } catch (e) {
      print('Error adding search history: $e');
    }
  }

  static List<String> getSearchHistory() {
    try {
      return _preferences.getStringList('search_history') ?? [];
    } catch (e) {
      print('Error getting search history: $e');
      return [];
    }
  }

  static Future<void> clearSearchHistory() async {
    try {
      await _preferences.remove('search_history');
    } catch (e) {
      print('Error clearing search history: $e');
    }
  }

  // Recent items
  static Future<void> addRecentItem(String type, Map<String, dynamic> item) async {
    try {
      final key = 'recent_${type}';
      final recentItems = getRecentItems(type);
      
      // Remove if already exists
      recentItems.removeWhere((element) => element['id'] == item['id']);
      
      // Add to beginning
      recentItems.insert(0, item);
      
      // Keep only last 20 items
      if (recentItems.length > 20) {
        recentItems.removeRange(20, recentItems.length);
      }
      
      await _preferences.setString(key, jsonEncode(recentItems));
    } catch (e) {
      print('Error adding recent item: $e');
    }
  }

  static List<Map<String, dynamic>> getRecentItems(String type) {
    try {
      final key = 'recent_${type}';
      final data = _preferences.getString(key);
      if (data != null) {
        final List<dynamic> jsonList = jsonDecode(data);
        return jsonList.map((item) => Map<String, dynamic>.from(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting recent items: $e');
      return [];
    }
  }

  static Future<void> clearRecentItems(String type) async {
    try {
      final key = 'recent_${type}';
      await _preferences.remove(key);
    } catch (e) {
      print('Error clearing recent items: $e');
    }
  }

  // App settings
  static Future<void> setAppSettings(Map<String, dynamic> settings) async {
    try {
      await _preferencesBox.put('app_settings', settings);
    } catch (e) {
      print('Error setting app settings: $e');
    }
  }

  static Map<String, dynamic> getAppSettings() {
    try {
      final settings = _preferencesBox.get('app_settings');
      if (settings != null) {
        return Map<String, dynamic>.from(settings);
      }
      return {};
    } catch (e) {
      print('Error getting app settings: $e');
      return {};
    }
  }

  // Data export/import
  static Map<String, dynamic> exportData() {
    try {
      return {
        'user': getUser()?.toJson(),
        'preferences': {
          'theme_mode': getThemeMode(),
          'language': getLanguage(),
          'biometric_enabled': getBiometricEnabled(),
          'notifications_enabled': getNotificationsEnabled(),
          'first_launch': getFirstLaunch(),
          'onboarding_completed': getOnboardingCompleted(),
        },
        'search_history': getSearchHistory(),
        'recent_items': {
          'invoices': getRecentItems('invoices'),
          'transactions': getRecentItems('transactions'),
        },
        'app_settings': getAppSettings(),
      };
    } catch (e) {
      print('Error exporting data: $e');
      return {};
    }
  }

  static Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Import user
      if (data['user'] != null) {
        await saveUser(User.fromJson(data['user']));
      }

      // Import preferences
      if (data['preferences'] != null) {
        final prefs = data['preferences'] as Map<String, dynamic>;
        if (prefs['theme_mode'] != null) await setThemeMode(prefs['theme_mode']);
        if (prefs['language'] != null) await setLanguage(prefs['language']);
        if (prefs['biometric_enabled'] != null) await setBiometricEnabled(prefs['biometric_enabled']);
        if (prefs['notifications_enabled'] != null) await setNotificationsEnabled(prefs['notifications_enabled']);
        if (prefs['first_launch'] != null) await setFirstLaunch(prefs['first_launch']);
        if (prefs['onboarding_completed'] != null) await setOnboardingCompleted(prefs['onboarding_completed']);
      }

      // Import search history
      if (data['search_history'] != null) {
        await _preferences.setStringList('search_history', List<String>.from(data['search_history']));
      }

      // Import recent items
      if (data['recent_items'] != null) {
        final recentItems = data['recent_items'] as Map<String, dynamic>;
        for (final entry in recentItems.entries) {
          await _preferences.setString('recent_${entry.key}', jsonEncode(entry.value));
        }
      }

      // Import app settings
      if (data['app_settings'] != null) {
        await setAppSettings(Map<String, dynamic>.from(data['app_settings']));
      }
    } catch (e) {
      print('Error importing data: $e');
    }
  }

  // Clear all data
  static Future<void> clearAllData() async {
    try {
      await clearUser();
      await clearCache();
      await clearSearchHistory();
      await _preferences.clear();
      await _preferencesBox.clear();
    } catch (e) {
      print('Error clearing all data: $e');
    }
  }

  // Get storage info
  static Map<String, dynamic> getStorageInfo() {
    try {
      return {
        'user_box_size': _userBox.length,
        'preferences_box_size': _preferencesBox.length,
        'cache_box_size': _cacheBox.length,
        'shared_preferences_keys': _preferences.getKeys().length,
      };
    } catch (e) {
      print('Error getting storage info: $e');
      return {};
    }
  }

  // Dispose
  static Future<void> dispose() async {
    try {
      await _userBox.close();
      await _preferencesBox.close();
      await _cacheBox.close();
    } catch (e) {
      print('Error disposing storage service: $e');
    }
  }
}
