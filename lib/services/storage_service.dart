import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip.dart';

class StorageService {
  static const String _tripsBoxName = 'trips';
  static const String _favoritePlacesKey = 'favorite_places';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TripAdapter());
    }

    // Open boxes
    await Hive.openBox<Trip>(_tripsBoxName);
  }

  // Trip operations
  static Box<Trip> get _tripsBox => Hive.box<Trip>(_tripsBoxName);

  static Future<void> saveTrip(Trip trip) async {
    await _tripsBox.put(trip.id, trip);
  }

  static Future<void> deleteTrip(String tripId) async {
    await _tripsBox.delete(tripId);
  }

  static Trip? getTrip(String tripId) {
    return _tripsBox.get(tripId);
  }

  static List<Trip> getAllTrips() {
    return _tripsBox.values.toList();
  }

  static Future<void> updateTrip(Trip trip) async {
    await _tripsBox.put(trip.id, trip);
  }

  // Get trips sorted by date
  static List<Trip> getTripsSorted({bool ascending = false}) {
    final trips = getAllTrips();
    trips.sort((a, b) {
      final comparison = a.startDate.compareTo(b.startDate);
      return ascending ? comparison : -comparison;
    });
    return trips;
  }

  // Get upcoming trips
  static List<Trip> getUpcomingTrips() {
    return getAllTrips().where((trip) => trip.isUpcoming).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
  }

  // Get past trips
  static List<Trip> getPastTrips() {
    return getAllTrips().where((trip) => trip.isPast).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  // Favorite places operations using SharedPreferences
  static Future<void> addFavoritePlace(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritePlacesKey) ?? [];
    if (!favorites.contains(placeId)) {
      favorites.add(placeId);
      await prefs.setStringList(_favoritePlacesKey, favorites);
    }
  }

  static Future<void> removeFavoritePlace(String placeId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritePlacesKey) ?? [];
    favorites.remove(placeId);
    await prefs.setStringList(_favoritePlacesKey, favorites);
  }

  static Future<List<String>> getFavoritePlaces() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritePlacesKey) ?? [];
  }

  static Future<bool> isFavorite(String placeId) async {
    final favorites = await getFavoritePlaces();
    return favorites.contains(placeId);
  }

  // Clear all data
  static Future<void> clearAllData() async {
    await _tripsBox.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
