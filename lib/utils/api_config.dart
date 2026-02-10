class ApiConfig {
  // Load API keys from environment variables
  static String get openTripMapApiKey =>
      const String.fromEnvironment('OPENTRIPMAP_API_KEY', defaultValue: '');

  static String get openWeatherApiKey =>
      const String.fromEnvironment('OPENWEATHER_API_KEY', defaultValue: '');

  static String get unsplashAccessKey =>
      const String.fromEnvironment('UNSPLASH_ACCESS_KEY', defaultValue: '');

  // API Base URLs
  static const String openTripMapBaseUrl =
      'https://api.opentripmap.com/0.1/en/places';
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String unsplashBaseUrl = 'https://api.unsplash.com';

  // Geocoding API
  static const String geocodingBaseUrl =
      'https://api.opentripmap.com/0.1/en/places';
}
