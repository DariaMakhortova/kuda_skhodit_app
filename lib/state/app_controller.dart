import 'package:flutter/foundation.dart';

import '../data/mock_places.dart';
import '../models/app_user.dart';
import '../models/place.dart';
import '../models/place_filter.dart';
import '../services/local_storage_service.dart';

class AppController extends ChangeNotifier {
  AppController._(this._storage);

  final LocalStorageService _storage;
  final List<Place> _places = List<Place>.from(mockPlaces);

  AppUser? _user;
  bool _isLoggedIn = false;
  PlaceFilter _filters = const PlaceFilter();
  Set<String> _savedPlaceIds = <String>{};
  int _selectedTabIndex = 0;

  static Future<AppController> bootstrap() async {
    final storage = LocalStorageService();
    await storage.init();

    final controller = AppController._(storage);
    controller._user = storage.loadUser();
    controller._isLoggedIn =
        storage.loadLoginStatus() && controller._user != null;
    controller._filters = storage.loadFilters();
    controller._savedPlaceIds = storage.loadSavedPlaceIds();
    return controller;
  }

  bool get isLoggedIn => _isLoggedIn;
  AppUser? get user => _user;
  int get selectedTabIndex => _selectedTabIndex;
  PlaceFilter get filters => _filters;
  List<Place> get places => List<Place>.unmodifiable(_places);

  String get firstName {
    final value = _user?.name.trim() ?? '';
    if (value.isEmpty) {
      return 'Гость';
    }

    return value.split(RegExp(r'\s+')).first;
  }

  List<String> get districts {
    final values = _places
        .map((place) => place.district)
        .toSet()
        .toList()
      ..sort();
    return values;
  }

  List<Place> get filteredPlaces {
    final items = _places.where((place) => _matchesFilters(place, _filters));
    final result = items.toList()
      ..sort((first, second) => second.rating.compareTo(first.rating));
    return result;
  }

  List<Place> get savedPlaces {
    final items = _places.where((place) => _savedPlaceIds.contains(place.id));
    final result = items.toList()
      ..sort((first, second) => second.rating.compareTo(first.rating));
    return result;
  }

  List<String> get activeFilterLabels {
    final labels = <String>[];

    if (_filters.category != null) {
      labels.add(_filters.category!.label);
    }
    if (_filters.priceLevel != null) {
      labels.add(_filters.priceLevel!.label);
    }
    if (_filters.highRatingOnly) {
      labels.add('Высокий рейтинг');
    }
    if (_filters.minimumRating > 0) {
      labels.add('От ${_filters.minimumRating.toStringAsFixed(1)}');
    }
    if (_filters.district != null && _filters.district!.isNotEmpty) {
      labels.add(_filters.district!);
    }
    if (_filters.openNowOnly) {
      labels.add('Открыто сейчас');
    }
    if (_filters.nearbyOnly) {
      labels.add('Рядом');
    }
    if (_filters.format != null) {
      labels.add(_filters.format!.label);
    }

    return labels;
  }

  int countForCategory(PlaceCategory category) {
    final categoryFilter = _filters.copyWith(category: category);
    return _places
        .where((place) => _matchesFilters(place, categoryFilter))
        .length;
  }

  bool isSaved(String placeId) {
    return _savedPlaceIds.contains(placeId);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _user = AppUser(
      name: name,
      email: email,
      password: password,
    );
    _isLoggedIn = true;
    _selectedTabIndex = 0;
    _filters = const PlaceFilter();
    _savedPlaceIds = <String>{};

    await _storage.saveUser(_user!);
    await _storage.saveLoginStatus(true);
    await _storage.saveFilters(_filters);
    await _storage.saveSavedPlaceIds(_savedPlaceIds);
    notifyListeners();
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (_user == null) {
      return 'Аккаунт не найден. Сначала зарегистрируйтесь.';
    }

    final normalizedEmail = email.trim().toLowerCase();
    final storedEmail = _user!.email.trim().toLowerCase();

    if (normalizedEmail != storedEmail || password != _user!.password) {
      return 'Неверная почта или пароль.';
    }

    _isLoggedIn = true;
    await _storage.saveLoginStatus(true);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _selectedTabIndex = 0;
    await _storage.saveLoginStatus(false);
    notifyListeners();
  }

  Future<void> deleteProfile() async {
    _user = null;
    _isLoggedIn = false;
    _selectedTabIndex = 0;
    _filters = const PlaceFilter();
    _savedPlaceIds = <String>{};
    await _storage.clearUserData();
    notifyListeners();
  }

  void setSelectedTab(int index) {
    if (_selectedTabIndex == index) {
      return;
    }

    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> openPlacesWithCategory(PlaceCategory category) async {
    _selectedTabIndex = 1;
    _filters = _filters.copyWith(category: category);
    await _persistFilters();
    notifyListeners();
  }

  void openPlacesTab() {
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void openSavedTab() {
    _selectedTabIndex = 2;
    notifyListeners();
  }

  Future<void> toggleFreeQuickFilter() async {
    final nextPrice = _filters.priceLevel == PriceLevel.free
        ? null
        : PriceLevel.free;
    await _setFilters(_filters.copyWith(priceLevel: nextPrice));
  }

  Future<void> toggleNearbyOnly() async {
    await _setFilters(
      _filters.copyWith(nearbyOnly: !_filters.nearbyOnly),
    );
  }

  Future<void> toggleHighRatingOnly() async {
    await _setFilters(
      _filters.copyWith(highRatingOnly: !_filters.highRatingOnly),
    );
  }

  Future<void> toggleOpenNowOnly() async {
    await _setFilters(
      _filters.copyWith(openNowOnly: !_filters.openNowOnly),
    );
  }

  Future<void> updateFilters(PlaceFilter filters) async {
    await _setFilters(filters);
  }

  Future<void> clearFilters({bool keepCategory = false}) async {
    final category = keepCategory ? _filters.category : null;
    await _setFilters(
      PlaceFilter(category: category),
    );
  }

  Future<void> toggleSaved(String placeId) async {
    if (_savedPlaceIds.contains(placeId)) {
      _savedPlaceIds.remove(placeId);
    } else {
      _savedPlaceIds.add(placeId);
    }

    await _storage.saveSavedPlaceIds(_savedPlaceIds);
    notifyListeners();
  }

  bool _matchesFilters(Place place, PlaceFilter filter) {
    if (filter.category != null && place.category != filter.category) {
      return false;
    }

    if (filter.priceLevel != null && place.priceLevel != filter.priceLevel) {
      return false;
    }

    final requiredRating = filter.highRatingOnly &&
            filter.minimumRating < 4.6
        ? 4.6
        : filter.minimumRating;

    if (requiredRating > 0 && place.rating < requiredRating) {
      return false;
    }

    final district = filter.district?.trim();
    if (district != null && district.isNotEmpty && place.district != district) {
      return false;
    }

    if (filter.openNowOnly && !place.isOpen) {
      return false;
    }

    if (filter.format != null && place.format != filter.format) {
      return false;
    }

    if (filter.nearbyOnly && !place.isNearby) {
      return false;
    }

    return true;
  }

  Future<void> _setFilters(PlaceFilter filters) async {
    _filters = filters;
    await _persistFilters();
    notifyListeners();
  }

  Future<void> _persistFilters() async {
    await _storage.saveFilters(_filters);
  }
}
