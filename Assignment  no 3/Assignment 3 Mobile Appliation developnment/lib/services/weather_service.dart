import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class WeatherException implements Exception {
  final String message;
  WeatherException(this.message);

  @override
  String toString() => message;
}

class WeatherService {
  final http.Client client;

  WeatherService({http.Client? client}) : client = client ?? http.Client();

  /// Fetches current weather for a specified city name
  Future<WeatherModel> fetchCurrentWeather(String city) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) {
      throw WeatherException('Please enter a valid city name.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/weather?q=${Uri.encodeComponent(cleanCity)}&appid=${ApiConstants.apiKey}&units=${ApiConstants.unit}',
    );

    try {
      final response = await client.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return WeatherModel.fromJson(data);
      } else if (response.statusCode == 404) {
        throw WeatherException('City "$cleanCity" not found. Please check spelling.');
      } else if (response.statusCode == 401) {
        throw WeatherException('Invalid API Key. Please verify your OpenWeatherMap key.');
      } else if (response.statusCode == 429) {
        throw WeatherException('API rate limit exceeded. Please try again later.');
      } else {
        throw WeatherException('Failed to load weather data. (Code: ${response.statusCode})');
      }
    } on SocketException {
      throw WeatherException('No internet connection. Please connect to Wi-Fi or cellular network.');
    } on http.ClientException {
      throw WeatherException('Network error occurred. Please try again.');
    } on FormatException {
      throw WeatherException('Bad data response format from weather server.');
    } catch (e) {
      if (e is WeatherException) rethrow;
      throw WeatherException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Fetches 5-day weather forecast for a specified city name
  Future<List<ForecastItem>> fetchWeatherForecast(String city) async {
    final cleanCity = city.trim();
    if (cleanCity.isEmpty) {
      throw WeatherException('Please enter a valid city name.');
    }

    final url = Uri.parse(
      '${ApiConstants.baseUrl}/forecast?q=${Uri.encodeComponent(cleanCity)}&appid=${ApiConstants.apiKey}&units=${ApiConstants.unit}',
    );

    try {
      final response = await client.get(url).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List list = data['list'] ?? [];
        return list.map((item) => ForecastItem.fromJson(item)).toList();
      } else {
        // Return empty forecast if secondary call fails but primary succeeded
        return [];
      }
    } catch (_) {
      return [];
    }
  }
}
