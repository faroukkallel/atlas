import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/country_provider.dart';
import 'screens/countries_list_screen.dart';

/// Main entry point of the Atlas app.
/// This app allows users to explore countries around the world.
void main() {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // Wrap the app with ChangeNotifierProvider for state management
    ChangeNotifierProvider(
      create: (context) => CountryProvider(),
      child: const MyApp(),
    ),
  );
}

/// Root widget of the application.
/// It sets up the MaterialApp with themes and navigation.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to dark mode changes from the provider
    return Consumer<CountryProvider>(
      builder: (context, provider, child) {
        return MaterialApp(
          title: 'Atlas',
          debugShowCheckedModeBanner: false,

          // Light theme configuration
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: const Color(0xFF2C3E50),
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2C3E50),
              secondary: Color(0xFF3498DB),
              surface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF2C3E50),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
                foregroundColor: Colors.white,
              ),
            ),
          ),

          // Dark theme configuration
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            primaryColor: const Color(0xFF2C3E50),
            scaffoldBackgroundColor: const Color(0xFF1A1A1A),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF2C3E50),
              secondary: Color(0xFF3498DB),
              surface: Color(0xFF2C2C2C),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF2C3E50),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF2C2C2C),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
                foregroundColor: Colors.white,
              ),
            ),
          ),

          // Use the provider's dark mode setting to determine theme
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

          // Set the home screen
          home: const CountriesListScreen(),
        );
      },
    );
  }
}
