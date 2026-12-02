class WeatherModel {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int pressure;
  final int humidity;
  final double windSpeed;
  final String weatherMain;
  final String description;
  final String iconCode;
  final int cloudiness;
  final int visibility;
  final DateTime sunrise;
  final DateTime sunset;
  final DateTime dateTime;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.pressure,
    required this.humidity,
    required this.windSpeed,
    required this.weatherMain,
    required this.description,
    required this.iconCode,
    required this.cloudiness,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.dateTime,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weatherList = (json['weather'] as List?) ?? [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};
    final wind = json['wind'] ?? {};
    final sys = json['sys'] ?? {};
    final clouds = json['clouds'] ?? {};

    return WeatherModel(
      cityName: json['name'] ?? 'Unknown City',
      country: sys['country'] ?? '',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0.0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0.0,
      tempMin: (main['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (main['temp_max'] as num?)?.toDouble() ?? 0.0,
      pressure: main['pressure'] ?? 0,
      humidity: main['humidity'] ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      weatherMain: weather['main'] ?? 'Clear',
      description: _capitalizeFirstLetter(weather['description'] ?? ''),
      iconCode: weather['icon'] ?? '01d',
      cloudiness: clouds['all'] ?? 0,
      visibility: json['visibility'] ?? 10000,
      sunrise: DateTime.fromMillisecondsSinceEpoch(
        ((sys['sunrise'] ?? 0) * 1000),
        isUtc: false,
      ),
      sunset: DateTime.fromMillisecondsSinceEpoch(
        ((sys['sunset'] ?? 0) * 1000),
        isUtc: false,
      ),
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] ?? 0) * 1000),
        isUtc: false,
      ),
    );
  }

  static String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }
}
