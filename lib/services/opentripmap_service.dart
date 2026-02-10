import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/place.dart';

class OpenTripMapService {
  final String _apiKey;
  static const String _baseUrl = 'https://api.opentripmap.com/0.1/en/places';

  OpenTripMapService() : _apiKey = dotenv.env['OPENTRIPMAP_API_KEY'] ?? '';

  // Get coordinates for a city name
  Future<Map<String, double>?> getCityCoordinates(String cityName) async {
    try {
      final url = Uri.parse('$_baseUrl/geoname?name=$cityName&apikey=$_apiKey');
      print('City Coords Request: $url');
      final response = await http.get(url);
      print('City Coords Response ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['lat'] != null && data['lon'] != null) {
          print(
            'Found coordinates for $cityName: ${data['lat']}, ${data['lon']}',
          );
          return {
            'lat': (data['lat'] as num).toDouble(),
            'lon': (data['lon'] as num).toDouble(),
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
    int radius = 5000, // in meters
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/radius?'
        'radius=$radius&'
        'lon=$longitude&'
        'lat=$latitude&'
        'kinds=interesting_places,tourist_facilities,cultural,museums,theatres,churches,historic,monuments,architecture&'
        'limit=$limit&'
        'apikey=$_apiKey',
      );

      final response = await http.get(url);

      print('Nearby Places Request: $url');
      print('Nearby Places Response ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final List<Place> places = [];

        for (var item in data) {
          if (item['name'] != null && item['name'].toString().isNotEmpty) {
            // Get detailed info for each place
            final detailedPlace = await getPlaceDetails(item['xid']);
            if (detailedPlace != null) {
              places.add(detailedPlace);
            }
          }
        }

        return places;
      }
      return [];
    } catch (e) {
      print('Error getting nearby places: $e');
      return [];
    }
  }

  // Get detailed information about a specific place
  Future<Place?> getPlaceDetails(String xid) async {
    try {
      final url = Uri.parse('$_baseUrl/xid/$xid?apikey=$_apiKey');
      final response = await http.get(url);

      // print('Place Details Request: $url'); // Too verbose to print every single place detail request

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Only return places with meaningful information
        if (data['name'] != null && data['name'].toString().isNotEmpty) {
          return Place.fromJson(data);
        }
      }
      return null;
    } catch (e) {
      print('Error getting place details: $e');
      return null;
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
}
