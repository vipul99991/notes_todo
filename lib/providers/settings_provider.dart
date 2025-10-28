import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/enhanced_app_theme.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _useSystemTheme = true;
  String _defaultView = 'grid'; // 'grid' or 'list'
  double _fontSize = 14.0;
  bool _showTutorial = true;
  bool _enableAnimations = true;
  bool _enableHapticFeedback = true;
  String _sortOrder = 'updated'; // 'updated', 'created', 'title', 'priority'
  bool _sortDescending = true;
  String _defaultCategory = '';
  bool _isFirstTime = true;
  ThemeVariant _themeVariant = ThemeVariant.blue;
  bool _notificationsEnabled = true;
  bool _autoBackupEnabled = false;

  // Getters
  bool get isDarkMode => _isDarkMode;
  bool get useSystemTheme => _useSystemTheme;
  String get defaultView => _defaultView;
  double get fontSize => _fontSize;
  bool get showTutorial => _showTutorial;
  bool get enableAnimations => _enableAnimations;
  bool get enableHapticFeedback => _enableHapticFeedback;
  String get sortOrder => _sortOrder;
  bool get sortDescending => _sortDescending;
  String get defaultCategory => _defaultCategory;
  bool get isFirstTime => _isFirstTime;
  ThemeVariant get themeVariant => _themeVariant;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoBackupEnabled => _autoBackupEnabled;

  static const String _keyDarkMode = 'dark_mode';
  static const String _keyUseSystemTheme = 'use_system_theme';
  static const String _keyDefaultView = 'default_view';
  static const String _keyFontSize = 'font_size';
  static const String _keyShowTutorial = 'show_tutorial';
  static const String _keyEnableAnimations = 'enable_animations';
  static const String _keyEnableHapticFeedback = 'enable_haptic_feedback';
  static const String _keySortOrder = 'sort_order';
  static const String _keySortDescending = 'sort_descending';
  static const String _keyDefaultCategory = 'default_category';
  static const String _keyIsFirstTime = 'is_first_time';
  static const String _keyThemeVariant = 'theme_variant';
  static const String _keyNotificationsEnabled = 'notifications_enabled';
  static const String _keyAutoBackupEnabled = 'auto_backup_enabled';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_keyDarkMode) ?? false;
    _useSystemTheme = prefs.getBool(_keyUseSystemTheme) ?? true;
    _defaultView = prefs.getString(_keyDefaultView) ?? 'grid';
    _fontSize = prefs.getDouble(_keyFontSize) ?? 14.0;
    _showTutorial = prefs.getBool(_keyShowTutorial) ?? true;
    _enableAnimations = prefs.getBool(_keyEnableAnimations) ?? true;
    _enableHapticFeedback = prefs.getBool(_keyEnableHapticFeedback) ?? true;
    _sortOrder = prefs.getString(_keySortOrder) ?? 'updated';
    _sortDescending = prefs.getBool(_keySortDescending) ?? true;
    _defaultCategory = prefs.getString(_keyDefaultCategory) ?? '';
    _isFirstTime = prefs.getBool(_keyIsFirstTime) ?? true;

    // Load theme variant
    final themeVariantString = prefs.getString(_keyThemeVariant) ?? 'blue';
    _themeVariant = ThemeVariant.values.firstWhere(
      (variant) => variant.toString().split('.').last == themeVariantString,
      orElse: () => ThemeVariant.blue,
    );

    _notificationsEnabled = prefs.getBool(_keyNotificationsEnabled) ?? true;
    _autoBackupEnabled = prefs.getBool(_keyAutoBackupEnabled) ?? false;

    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  Future<void> setUseSystemTheme(bool value) async {
    _useSystemTheme = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyUseSystemTheme, value);
  }

  Future<void> setDefaultView(String value) async {
    _defaultView = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDefaultView, value);
  }

  Future<void> setFontSize(double value) async {
    _fontSize = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontSize, value);
  }

  Future<void> setShowTutorial(bool value) async {
    _showTutorial = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShowTutorial, value);
  }

  Future<void> setEnableAnimations(bool value) async {
    _enableAnimations = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnableAnimations, value);
  }

  Future<void> setEnableHapticFeedback(bool value) async {
    _enableHapticFeedback = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnableHapticFeedback, value);
  }

  Future<void> setSortOrder(String value) async {
    _sortOrder = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySortOrder, value);
  }

  Future<void> setSortDescending(bool value) async {
    _sortDescending = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySortDescending, value);
  }

  Future<void> setDefaultCategory(String value) async {
    _defaultCategory = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDefaultCategory, value);
  }

  Future<void> setFirstTime(bool value) async {
    _isFirstTime = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsFirstTime, value);
  }

  Future<void> setThemeVariant(ThemeVariant variant) async {
    _themeVariant = variant;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeVariant, variant.toString().split('.').last);
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotificationsEnabled, value);
  }

  Future<void> setAutoBackup(bool value) async {
    _autoBackupEnabled = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyAutoBackupEnabled, value);
  }

  // Convenience methods for settings screen
  bool get autoSave => true; // Always auto-save for now
  bool get hapticFeedback => _enableHapticFeedback;
  bool get animationsEnabled => _enableAnimations;

  Future<void> toggleTheme() async {
    await setDarkMode(!_isDarkMode);
  }

  Future<void> toggleAutoSave() async {
    // Auto-save is always enabled for now
    // Could be implemented later with actual toggle functionality
  }

  Future<void> toggleHapticFeedback() async {
    await setEnableHapticFeedback(!_enableHapticFeedback);
  }

  Future<void> toggleAnimations() async {
    await setEnableAnimations(!_enableAnimations);
  }

  Future<void> resetToDefaults() async {
    _isDarkMode = false;
    _useSystemTheme = true;
    _defaultView = 'grid';
    _fontSize = 14.0;
    _showTutorial = true;
    _enableAnimations = true;
    _enableHapticFeedback = true;
    _sortOrder = 'updated';
    _sortDescending = true;
    _defaultCategory = '';
    _isFirstTime = true;

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
