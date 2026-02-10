import 'package:flutter/foundation.dart';
import '../models/place.dart';
import '../models/weather.dart';
import '../models/trip.dart';
import '../services/google_places_service.dart';
import '../services/weather_service.dart';
import '../services/unsplash_service.dart';
import '../services/storage_service.dart';

class TripProvider with ChangeNotifier {
  final GooglePlacesService _placesService = GooglePlacesService();
  final WeatherService _weatherService = WeatherService();
  final UnsplashService _unsplashService = UnsplashService();

  List<Place> _searchResults = [];
  List<Trip> _savedTrips = [];
  Weather? _currentWeather;
  bool _isLoading = false;
  String? _errorMessage;
  String _currentDestination = '';

  // Getters
  List<Place> get searchResults => _searchResults;
  List<Trip> get savedTrips => _savedTrips;
  Weather? get currentWeather => _currentWeather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get currentDestination => _currentDestination;

  // Search for places by city
  Future<void> searchDestination(String cityName) async {
    _isLoading = true;
    _errorMessage = null;
    _currentDestination = cityName;
    notifyListeners();

    try {
      // Fetch places
      var places = await _placesService.searchPlacesByCity(cityName);

      // Fetch images for places if missing
      for (int i = 0; i < places.length; i++) {
        if (places[i].imageUrl == null || places[i].imageUrl!.isEmpty) {
          final imageUrl = await _unsplashService.getDestinationPhoto(
            '${places[i].name} ${places[i].category ?? ''}',
          );
          if (imageUrl != null) {
            places[i] = places[i].copyWith(imageUrl: imageUrl);
          }
        }
      }

      _searchResults = places;

      // Also fetch weather for the destination
      await fetchWeather(cityName);
    } catch (e) {
      _errorMessage = 'Failed to search destination: $e';
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch weather for a destination
  Future<void> fetchWeather(String cityName) async {
    try {
      final weather = await _weatherService.getWeatherByCity(cityName);
      _currentWeather = weather;
      notifyListeners();
    } catch (e) {
      print('Failed to fetch weather: $e');
    }
  }

  // Load saved trips
  Future<void> loadSavedTrips() async {
    try {
      _savedTrips = StorageService.getAllTrips();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load saved trips: $e';
      notifyListeners();
    }
  }

  // Save a new trip
  Future<void> saveTrip(Trip trip) async {
    try {
      await StorageService.saveTrip(trip);
      await loadSavedTrips();
    } catch (e) {
      _errorMessage = 'Failed to save trip: $e';
      notifyListeners();
    }
  }

  // Delete a trip
  Future<void> deleteTrip(String tripId) async {
    try {
      await StorageService.deleteTrip(tripId);
      await loadSavedTrips();
    } catch (e) {
      _errorMessage = 'Failed to delete trip: $e';
      notifyListeners();
    }
  }

  // Update a trip
  Future<void> updateTrip(Trip trip) async {
    try {
      await StorageService.updateTrip(trip);
      await loadSavedTrips();
    } catch (e) {
      _errorMessage = 'Failed to update trip: $e';
      notifyListeners();
    }
  }

  // Get upcoming trips
  List<Trip> getUpcomingTrips() {
    return StorageService.getUpcomingTrips();
  }

  // Get past trips
  List<Trip> getPastTrips() {
    return StorageService.getPastTrips();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear search results
  void clearSearchResults() {
    _searchResults = [];
    _currentWeather = null;
    _currentDestination = '';
    notifyListeners();
  }
}
