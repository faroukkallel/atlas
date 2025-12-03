import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/country.dart';

/// Service class responsible for making HTTP requests to the REST Countries API.
/// This class handles all network operations and error handling.
class ApiService {
  // Base URL for the REST Countries API
  static const String baseUrl = 'https://restcountries.com/v3.1';

  /// Fetches all countries from the API.
  /// Returns a list of Country objects if successful.
  /// Throws an Exception if the request fails.
  Future<List<Country>> getAllCountries() async {
    try {
      // Fields required by the Country model
      const fields = 'name,capital,population,region,flags,area,languages,currencies,timezones,cca3';

      // Make the HTTP GET request
      final response = await http.get(
        Uri.parse('$baseUrl/all?fields=$fields'),
        headers: {
          'Accept': 'application/json',
        },
      );

      // Check if the request was successful (status code 200)
      if (response.statusCode == 200) {
        // Parse the JSON response
        List<dynamic> jsonData = json.decode(response.body);

        // Convert each JSON object to a Country object
        List<Country> countries = jsonData
            .map((countryJson) => Country.fromJson(countryJson))
            .toList();

        // Sort countries alphabetically by name by default
        countries.sort((a, b) => a.name.compareTo(b.name));

        return countries;
      } else {
        // If the server returns an error status code
        throw Exception('Failed to load countries. Status: ${response.statusCode}');
      }
    } catch (e) {
      // Catch any errors (network issues, parsing errors, etc.)
      // Re-throw with a more descriptive message
      throw Exception('Error fetching countries: $e');
    }
  }

  /// Fetches a single country by its name.
  /// This could be useful for future enhancements.
  Future<Country?> getCountryByName(String name) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/name/$name'),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        if (jsonData.isNotEmpty) {
          return Country.fromJson(jsonData[0]);
        }
        return null;
      } else {
        throw Exception('Country not found');
      }
    } catch (e) {
      throw Exception('Error fetching country: $e');
    }
  }
}
