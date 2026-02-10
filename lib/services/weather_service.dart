import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/weather.dart';

class WeatherService {
  final String _apiKey;
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  WeatherService() : _apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  // Get current weather by city name
  Future<Weather?> getWeatherByCity(String cityName) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting weather by city: $e');
      return null;
    }
  }

  // Get current weather by coordinates
  Future<Weather?> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/weather?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Weather.fromJson(data);
      }
      return null;
    } catch (e) {
      print('Error getting weather by coordinates: $e');
      return null;
    }
  }

  // Get 5-day forecast
  Future<List<Weather>> getForecast(String cityName) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/forecast?q=$cityName&appid=$_apiKey&units=metric',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> forecastList = data['list'] ?? [];

        return forecastList.map((item) => Weather.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting forecast: $e');
      return [];
    }
  }
}
