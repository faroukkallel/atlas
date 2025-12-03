import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/country.dart';
import '../providers/country_provider.dart';

/// CountryInfoScreen displays detailed information about a selected country.
/// This is a StatefulWidget as required by the professor.
class CountryInfoScreen extends StatefulWidget {
  final Country country;

  const CountryInfoScreen({
    super.key,
    required this.country,
  });

  @override
  State<CountryInfoScreen> createState() => _CountryInfoScreenState();
}

class _CountryInfoScreenState extends State<CountryInfoScreen>
    with SingleTickerProviderStateMixin {
  // Animation controller for fade-in effect
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Setup fade animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CountryProvider>(
      builder: (context, provider, child) {
        final isFavorite = provider.isFavorite(widget.country.cca3);
        final isDarkMode = provider.isDarkMode;

        return Scaffold(
          backgroundColor:
              isDarkMode ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F5),
          appBar: AppBar(
            backgroundColor: const Color(0xFF2C3E50),
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              widget.country.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              // Favorite button in AppBar
              IconButton(
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    key: ValueKey(isFavorite),
                    color: isFavorite ? Colors.red : Colors.white,
                  ),
                ),
                onPressed: () {
                  provider.toggleFavorite(widget.country.cca3);
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                // Flag image with Hero animation
                Hero(
                  tag: 'flag_${widget.country.cca3}',
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    color: Colors.grey[200],
                    child: Image.network(
                      widget.country.flag,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(
                            Icons.flag,
                            size: 80,
                            color: Colors.grey[500],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Country info card
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Card(
                      color:
                          isDarkMode ? const Color(0xFF2C2C2C) : Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          _buildInfoTile(
                            Icons.people,
                            'Population',
                            widget.country.formattedPopulation,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.public,
                            'Region',
                            widget.country.region,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.location_city,
                            'Capital',
                            widget.country.capital,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.map,
                            'Area',
                            widget.country.formattedArea,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.language,
                            'Languages',
                            widget.country.languagesString,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.attach_money,
                            'Currency',
                            widget.country.currency,
                            isDarkMode,
                          ),
                          _buildDivider(isDarkMode),
                          _buildInfoTile(
                            Icons.access_time,
                            'Timezone',
                            widget.country.timezone,
                            isDarkMode,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Build a ListTile for displaying country information
  Widget _buildInfoTile(
    IconData icon,
    String title,
    String value,
    bool isDarkMode,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF3498DB).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: const Color(0xFF3498DB),
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
        ),
      ),
      subtitle: Text(
        value,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: isDarkMode ? Colors.white : const Color(0xFF2C3E50),
        ),
      ),
    );
  }

  /// Build a divider between info tiles
  Widget _buildDivider(bool isDarkMode) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: isDarkMode ? Colors.grey[700] : Colors.grey[300],
    );
  }
}
