/// Country model class that represents a country from the REST Countries API.
/// This class holds all the information about a country that we display in the app.
class Country {
  final String name;
  final String capital;
  final int population;
  final String region;
  final String flag; // URL to the flag image
  final double area;
  final List<String> languages;
  final String currency;
  final String timezone;
  final String cca3; // Country code for unique identification

  Country({
    required this.name,
    required this.capital,
    required this.population,
    required this.region,
    required this.flag,
    required this.area,
    required this.languages,
    required this.currency,
    required this.timezone,
    required this.cca3,
  });

  /// Factory constructor to create a Country from JSON data.
  /// The API returns complex nested structures, so we need to carefully extract each field.
  factory Country.fromJson(Map<String, dynamic> json) {
    // Extract the common name from the nested name object
    String name = json['name']?['common'] ?? 'Unknown';

    // Capital is an array, we take the first one or show 'N/A'
    String capital = 'N/A';
    if (json['capital'] != null && (json['capital'] as List).isNotEmpty) {
      capital = json['capital'][0];
    }

    // Population is a simple integer
    int population = json['population'] ?? 0;

    // Region is a simple string
    String region = json['region'] ?? 'Unknown';

    // Flag URL from the flags object (we use the PNG version)
    String flag = json['flags']?['png'] ?? '';

    // Area in square kilometers
    double area = (json['area'] ?? 0).toDouble();

    // Languages is an object with language codes as keys
    // We extract just the language names
    List<String> languages = [];
    if (json['languages'] != null) {
      languages = (json['languages'] as Map<String, dynamic>)
          .values
          .map((e) => e.toString())
          .toList();
    }

    // Currency - we extract the name of the first currency
    String currency = 'N/A';
    if (json['currencies'] != null) {
      Map<String, dynamic> currencies = json['currencies'];
      if (currencies.isNotEmpty) {
        var firstCurrency = currencies.values.first;
        currency = '${firstCurrency['name']} (${firstCurrency['symbol'] ?? ''})';
      }
    }

    // Timezone - we take the first timezone from the array
    String timezone = 'N/A';
    if (json['timezones'] != null && (json['timezones'] as List).isNotEmpty) {
      timezone = json['timezones'][0];
    }

    // Country code for unique identification
    String cca3 = json['cca3'] ?? '';

    return Country(
      name: name,
      capital: capital,
      population: population,
      region: region,
      flag: flag,
      area: area,
      languages: languages,
      currency: currency,
      timezone: timezone,
      cca3: cca3,
    );
  }

  /// Helper method to format population with commas for readability
  String get formattedPopulation {
    return population.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  /// Helper method to format area with commas
  String get formattedArea {
    return '${area.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )} km²';
  }

  /// Get languages as a comma-separated string
  String get languagesString {
    return languages.isEmpty ? 'N/A' : languages.join(', ');
  }
}
