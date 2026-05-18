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
    if (value.isEmpty) return 'Гость';
    return value.split(RegExp(r'\s+')).first;
  }

  List<String> get districts {
    final values = _places.map((p) => p.district).toSet().toList()..sort();
    return values;
  }

  List<Place> get filteredPlaces {
    return _places.where((p) => _matchesFilters(p, _filters)).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
  }

  List<Place> get savedPlaces {
    final items = _places.where((p) => _savedPlaceIds.contains(p.id));
    return items.toList()..sort((a, b) => b.rating.compareTo(a.rating));
  }

  List<String> get activeFilterLabels {
    final labels = <String>[];
    if (_filters.category != null) labels.add(_filters.category!.label);
    if (_filters.priceLevel != null) labels.add(_filters.priceLevel!.label);
    if (_filters.highRatingOnly) labels.add('Высокий рейтинг');
    if (_filters.minimumRating > 0)
      labels.add('От ${_filters.minimumRating.toStringAsFixed(1)}');
    if (_filters.district?.isNotEmpty ?? false) labels.add(_filters.district!);
    if (_filters.openNowOnly) labels.add('Открыто сейчас');
    if (_filters.nearbyOnly) labels.add('Рядом');
    if (_filters.format != null) labels.add(_filters.format!.label);
    return labels;
  }

  int countForCategory(PlaceCategory category) {
    final f = _filters.copyWith(category: category);
    return _places.where((p) => _matchesFilters(p, f)).length;
  }

  bool isSaved(String placeId) => _savedPlaceIds.contains(placeId);

  Future<void> register(
      {required String name,
      required String email,
      required String password}) async {
    _user = AppUser(name: name, email: email, password: password);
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

  Future<String?> login(
      {required String email, required String password}) async {
    if (_user == null) return 'Аккаунт не найден. Сначала зарегистрируйтесь.';
    if (email.trim().toLowerCase() != _user!.email.trim().toLowerCase() ||
        password != _user!.password) {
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
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> toggleCategoryOnHome(PlaceCategory category) async {
    _filters = _filters.copyWith(
      category: _filters.category == category ? null : category,
    );
    await _persistFilters();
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
    _filters = _filters.copyWith(
      priceLevel:
          _filters.priceLevel == PriceLevel.free ? null : PriceLevel.free,
    );
    await _persistFilters();
    notifyListeners();
  }

  Future<void> toggleNearbyOnly() async {
    _filters = _filters.copyWith(nearbyOnly: !_filters.nearbyOnly);
    await _persistFilters();
    notifyListeners();
  }

  Future<void> toggleHighRatingOnly() async {
    _filters = _filters.copyWith(highRatingOnly: !_filters.highRatingOnly);
    await _persistFilters();
    notifyListeners();
  }

  Future<void> toggleOpenNowOnly() async {
    _filters = _filters.copyWith(openNowOnly: !_filters.openNowOnly);
    await _persistFilters();
    notifyListeners();
  }

  Future<void> updateFilters(PlaceFilter newFilters) async {
    await _setFilters(newFilters);
  }

  Future<void> clearFilters({bool keepCategory = false}) async {
    final category = keepCategory ? _filters.category : null;
    await _setFilters(PlaceFilter(category: category));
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

  bool _matchesFilters(Place place, PlaceFilter f) {
    if (f.category != null && place.category != f.category) return false;
    if (f.priceLevel != null && place.priceLevel != f.priceLevel) return false;
    final requiredRating =
        f.highRatingOnly && f.minimumRating < 4.6 ? 4.6 : f.minimumRating;
    if (requiredRating > 0 && place.rating < requiredRating) return false;
    final district = f.district?.trim();
    if (district?.isNotEmpty == true && place.district != district)
      return false;
    if (f.openNowOnly && !place.isOpen) return false;
    if (f.format != null && place.format != f.format) return false;
    if (f.nearbyOnly && !place.isNearby) return false;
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
