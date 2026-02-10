import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class UnsplashService {
  final String _accessKey;
  static const String _baseUrl = 'https://api.unsplash.com';

  UnsplashService() : _accessKey = dotenv.env['UNSPLASH_ACCESS_KEY'] ?? '';

  // Search photos by query
  Future<List<String>> searchPhotos(String query, {int perPage = 10}) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/search/photos?query=$query&per_page=$perPage&client_id=$_accessKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> results = data['results'] ?? [];

        return results
            .map((photo) => photo['urls']['regular'] as String)
            .toList();
      }
      return [];
    } catch (e) {
      print('Error searching photos: $e');
      return [];
    }
  }

  // Get a random photo by query
  Future<String?> getRandomPhoto(String query) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/photos/random?query=$query&client_id=$_accessKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['urls']['regular'] as String?;
      }
      return null;
    } catch (e) {
      print('Error getting random photo: $e');
      return null;
    }
  }

  // Get photo for a destination
  Future<String?> getDestinationPhoto(String destination) async {
    final photos = await searchPhotos(
      '$destination travel tourism',
      perPage: 1,
    );
    return photos.isNotEmpty ? photos.first : null;
  }
}
