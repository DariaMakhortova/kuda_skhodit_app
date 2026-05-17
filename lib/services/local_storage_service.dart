import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/place_filter.dart';

class LocalStorageService {
  static const String _userKey = 'user_data';
  static const String _loggedInKey = 'is_logged_in';
  static const String _savedPlacesKey = 'saved_places';
  static const String _filtersKey = 'selected_filters';

  SharedPreferences? _preferences;

  Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  SharedPreferences get _prefs => _preferences!;

  Future<void> saveUser(AppUser user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toMap()));
  }

  AppUser? loadUser() {
    final rawUser = _prefs.getString(_userKey);
    if (rawUser == null || rawUser.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawUser);
      return AppUser.fromMap(Map<String, dynamic>.from(decoded as Map));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLoginStatus(bool value) async {
    await _prefs.setBool(_loggedInKey, value);
  }

  bool loadLoginStatus() {
    return _prefs.getBool(_loggedInKey) ?? false;
  }

  Future<void> saveSavedPlaceIds(Iterable<String> ids) async {
    await _prefs.setStringList(_savedPlacesKey, ids.toList());
  }

  Set<String> loadSavedPlaceIds() {
    return _prefs.getStringList(_savedPlacesKey)?.toSet() ?? <String>{};
  }

  Future<void> saveFilters(PlaceFilter filter) async {
    await _prefs.setString(_filtersKey, jsonEncode(filter.toMap()));
  }

  PlaceFilter loadFilters() {
    final rawFilters = _prefs.getString(_filtersKey);
    if (rawFilters == null || rawFilters.isEmpty) {
      return const PlaceFilter();
    }

    try {
      final decoded = jsonDecode(rawFilters);
      return PlaceFilter.fromMap(Map<String, dynamic>.from(decoded as Map));
    } catch (_) {
      return const PlaceFilter();
    }
  }

  Future<void> clearUserData() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_loggedInKey);
    await _prefs.remove(_savedPlacesKey);
    await _prefs.remove(_filtersKey);
  }
}
