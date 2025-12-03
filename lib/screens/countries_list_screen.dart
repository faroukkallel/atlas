import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/country_provider.dart';
import '../widgets/country_card.dart';

/// CountriesListScreen is the main screen of the app.
/// It displays a grid of all countries with search, sort, and theme toggle features.
class CountriesListScreen extends StatefulWidget {
  const CountriesListScreen({super.key});

  @override
  State<CountriesListScreen> createState() => _CountriesListScreenState();
}

class _CountriesListScreenState extends State<CountriesListScreen> {
  // Controller for the search text field
  final TextEditingController _searchController = TextEditingController();

  // Track if search bar is expanded
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Fetch countries when screen loads
    // Using addPostFrameCallback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CountryProvider>(context, listen: false).fetchCountries();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Show the sorting options bottom sheet
  void _showSortOptions(BuildContext context) {
    final provider = Provider.of<CountryProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sort By',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Sort options
                  _buildSortOption(
                    context,
                    'Name (A-Z)',
                    SortType.nameAZ,
                    provider.sortType,
                    setModalState,
                  ),
                  _buildSortOption(
                    context,
                    'Name (Z-A)',
                    SortType.nameZA,
                    provider.sortType,
                    setModalState,
                  ),
                  _buildSortOption(
                    context,
                    'Population (High to Low)',
                    SortType.populationHighLow,
                    provider.sortType,
                    setModalState,
                  ),
                  const SizedBox(height: 20),
                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3498DB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Apply',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Build a single sort option radio button
  Widget _buildSortOption(
    BuildContext context,
    String title,
    SortType value,
    SortType groupValue,
    StateSetter setModalState,
  ) {
    final provider = Provider.of<CountryProvider>(context, listen: false);

    return RadioListTile<SortType>(
      title: Text(
        title,
        style: const TextStyle(color: Color(0xFF2C3E50)),
      ),
      value: value,
      groupValue: groupValue,
      activeColor: const Color(0xFF3498DB),
      onChanged: (SortType? newValue) {
        if (newValue != null) {
          provider.sortCountries(newValue);
          setModalState(() {}); // Refresh modal UI
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CountryProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: provider.isDarkMode
              ? const Color(0xFF1A1A1A)
              : const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFF2C3E50),
            foregroundColor: Colors.white,
            elevation: 0,
            title: _isSearching
                ? _buildSearchField(provider)
                : const Text(
                    'Atlas',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
            actions: [
              // Search toggle button
              IconButton(
                icon: Icon(_isSearching ? Icons.close : Icons.search),
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchController.clear();
                      provider.clearSearch();
                    }
                  });
                },
              ),
              // Theme toggle button
              IconButton(
                icon: Icon(
                  provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                onPressed: () => provider.toggleDarkMode(),
              ),
              // Sort button
              IconButton(
                icon: const Icon(Icons.sort),
                onPressed: () => _showSortOptions(context),
              ),
            ],
          ),
          body: _buildBody(provider),
        );
      },
    );
  }

  /// Build the search text field for the AppBar
  Widget _buildSearchField(CountryProvider provider) {
    return TextField(
      controller: _searchController,
      autofocus: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Search countries...',
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
        border: InputBorder.none,
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear, color: Colors.white),
                onPressed: () {
                  _searchController.clear();
                  provider.clearSearch();
                },
              )
            : null,
      ),
      onChanged: (value) {
        provider.searchCountries(value);
        setState(() {}); // Refresh to show/hide clear button
      },
    );
  }

  /// Build the main body content
  Widget _buildBody(CountryProvider provider) {
    // Show loading spinner
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Color(0xFF3498DB),
            ),
            SizedBox(height: 16),
            Text(
              'Loading countries...',
              style: TextStyle(
                color: Color(0xFF2C3E50),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    // Show error state
    if (provider.error.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load countries',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.error,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => provider.fetchCountries(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Show empty state if no countries found
    if (provider.countries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No countries found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            if (provider.searchQuery.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Try a different search term',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Show the grid of countries with pull-to-refresh
    return RefreshIndicator(
      color: const Color(0xFF3498DB),
      onRefresh: () => provider.fetchCountries(),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.85, // Adjust for card proportions
        ),
        itemCount: provider.countries.length,
        itemBuilder: (context, index) {
          final country = provider.countries[index];
          return CountryCard(
            country: country,
            index: index,
          );
        },
      ),
    );
  }
}
