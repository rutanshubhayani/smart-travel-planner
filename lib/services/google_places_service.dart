import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/place.dart';

class GooglePlacesService {
  final String _apiKey;
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  GooglePlacesService() : _apiKey = dotenv.env['GOOGLE_PLACES_API_KEY'] ?? '';

  // Get coordinates and basic info for a city
  Future<Map<String, double>?> getCityCoordinates(String cityName) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/textsearch/json?query=$cityName&key=$_apiKey',
      );

      print('Google City Search Request: $url');
      final response = await http.get(url);
      print('Google City Search Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && (data['results'] as List).isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          return {
            'lat': (location['lat'] as num).toDouble(),
            'lon': (location['lng'] as num).toDouble(),
          };
        }
      }
      return null;
    } catch (e) {
      print('Error getting city coordinates: $e');
      return null;
    }
  }

  // Get tourist places near coordinates
  Future<List<Place>> getPlacesNearby({
    required double latitude,
    required double longitude,
    int radius = 5000,
    String type = 'tourist_attraction',
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/nearbysearch/json?'
        'location=$latitude,$longitude&'
        'radius=$radius&'
        'type=$type&'
        'key=$_apiKey',
      );

      print('Google Nearby Search Request: $url');
      final response = await http.get(url);
      print('Google Nearby Search Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' || data['status'] == 'ZERO_RESULTS') {
          final List results = data['results'] ?? [];
          return results
              .map((json) => Place.fromGoogleJson(json, _apiKey))
              .toList();
        } else {
          print(
            'Google API Error: ${data['status']} - ${data['error_message']}',
          );
        }
      }
      return [];
    } catch (e) {
      print('Error getting nearby places: $e');
      return [];
    }
  }

  // Search places by city name
  Future<List<Place>> searchPlacesByCity(String cityName) async {
    final coordinates = await getCityCoordinates(cityName);
    if (coordinates == null) {
      return [];
    }

    return await getPlacesNearby(
      latitude: coordinates['lat']!,
      longitude: coordinates['lon']!,
    );
  }

  // Get Place Details (optional, mostly for additional photos or reviews)
  Future<Place?> getPlaceDetails(String placeId) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/details/json?place_id=$placeId&fields=name,rating,formatted_address,photos,editorial_summary,geometry,types,vicinity&key=$_apiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          final result = data['result'];
          // Add place_id to result as it's not in the 'result' object usually, but we need it
          result['place_id'] = placeId;
          return Place.fromGoogleJson(result, _apiKey);
        }
      }
      return null;
    } catch (e) {
      print('Error getting place details: $e');
      return null;
    }
  }
}
