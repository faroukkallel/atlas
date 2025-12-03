import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/country.dart';
import '../services/api_service.dart';

/// Enum to represent different sorting options
enum SortType {
  nameAZ,    // Sort by name A to Z
  nameZA,    // Sort by name Z to A
  populationHighLow, // Sort by population high to low
}

/// CountryProvider manages the state of countries data in the app.
/// It extends ChangeNotifier so widgets can listen to state changes.
class CountryProvider extends ChangeNotifier {
  // Private list of all countries fetched from API
  List<Country> _countries = [];

  // Private list of filtered countries (after search)
  List<Country> _filteredCountries = [];

  // Loading state
  bool _isLoading = false;

  // Error message (empty if no error)
  String _error = '';

  // Current search query
  String _searchQuery = '';

  // Set of favorite country codes (using cca3 for unique identification)
  Set<String> _favorites = {};

  // Current sort type
  SortType _sortType = SortType.nameAZ;

  // Dark mode preference
  bool _isDarkMode = false;

  // Getters for accessing private state
  List<Country> get countries => _filteredCountries;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get searchQuery => _searchQuery;
  SortType get sortType => _sortType;
  bool get isDarkMode => _isDarkMode;
  Set<String> get favorites => _favorites;

  // API service instance
  final ApiService _apiService = ApiService();

  /// Constructor - loads saved preferences when created
  CountryProvider() {
    _loadPreferences();
  }

  /// Load saved preferences (favorites and dark mode) from SharedPreferences
  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load favorites
      List<String>? savedFavorites = prefs.getStringList('favorites');
      if (savedFavorites != null) {
        _favorites = savedFavorites.toSet();
      }

      // Load dark mode preference
      _isDarkMode = prefs.getBool('darkMode') ?? false;

      notifyListeners();
    } catch (e) {
      // If preferences can't be loaded, continue with defaults
      debugPrint('Error loading preferences: $e');
    }
  }

  /// Save favorites to SharedPreferences
  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorites', _favorites.toList());
    } catch (e) {
      debugPrint('Error saving favorites: $e');
    }
  }

  /// Save dark mode preference to SharedPreferences
  Future<void> _saveDarkMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('darkMode', _isDarkMode);
    } catch (e) {
      debugPrint('Error saving dark mode preference: $e');
    }
  }

  /// Fetch all countries from the API
  Future<void> fetchCountries() async {
    // Set loading state
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      // Fetch countries from API
      _countries = await _apiService.getAllCountries();
      _filteredCountries = List.from(_countries);

      // Apply current sort
      _applySorting();

      // Apply current search filter if there is one
      if (_searchQuery.isNotEmpty) {
        _applySearch();
      }

      _error = '';
    } catch (e) {
      // Handle errors
      _error = e.toString();
      _countries = [];
      _filteredCountries = [];
    }

    // Set loading complete
    _isLoading = false;
    notifyListeners();
  }

  /// Search countries by name or capital
  void searchCountries(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  /// Apply search filter to the countries list
  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredCountries = List.from(_countries);
    } else {
      String queryLower = _searchQuery.toLowerCase();
      _filteredCountries = _countries.where((country) {
        return country.name.toLowerCase().contains(queryLower) ||
               country.capital.toLowerCase().contains(queryLower) ||
               country.region.toLowerCase().contains(queryLower);
      }).toList();
    }
    _applySorting();
  }

  /// Sort countries based on the selected sort type
  void sortCountries(SortType sortType) {
    _sortType = sortType;
    _applySorting();
    notifyListeners();
  }

  /// Apply sorting to the filtered countries list
  void _applySorting() {
    switch (_sortType) {
      case SortType.nameAZ:
        _filteredCountries.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortType.nameZA:
        _filteredCountries.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortType.populationHighLow:
        _filteredCountries.sort((a, b) => b.population.compareTo(a.population));
        break;
    }
  }

  /// Check if a country is in favorites
  bool isFavorite(String countryCode) {
    return _favorites.contains(countryCode);
  }

  /// Toggle favorite status for a country
  void toggleFavorite(String countryCode) {
    if (_favorites.contains(countryCode)) {
      _favorites.remove(countryCode);
    } else {
      _favorites.add(countryCode);
    }
    _saveFavorites();
    notifyListeners();
  }

  /// Toggle dark mode
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _saveDarkMode();
    notifyListeners();
  }

  /// Set dark mode directly
  void setDarkMode(bool value) {
    _isDarkMode = value;
    _saveDarkMode();
    notifyListeners();
  }

  /// Clear search and show all countries
  void clearSearch() {
    _searchQuery = '';
    _filteredCountries = List.from(_countries);
    _applySorting();
    notifyListeners();
  }

  /// Get a specific country by its code
  Country? getCountryByCode(String code) {
    try {
      return _countries.firstWhere((country) => country.cca3 == code);
    } catch (e) {
      return null;
    }
  }
}
