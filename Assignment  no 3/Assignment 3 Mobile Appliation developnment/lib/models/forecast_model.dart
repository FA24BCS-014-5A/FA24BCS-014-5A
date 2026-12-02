class ForecastItem {
  final DateTime dateTime;
  final double temp;
  final double tempMin;
  final double tempMax;
  final String weatherMain;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;

  ForecastItem({
    required this.dateTime,
    required this.temp,
    required this.tempMin,
    required this.tempMax,
    required this.weatherMain,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
  });

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final main = json['main'] ?? {};
    final weatherList = (json['weather'] as List?) ?? [];
    final weather = weatherList.isNotEmpty ? weatherList[0] : {};
    final wind = json['wind'] ?? {};

    return ForecastItem(
      dateTime: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] ?? 0) * 1000),
        isUtc: false,
      ),
      temp: (main['temp'] as num?)?.toDouble() ?? 0.0,
      tempMin: (main['temp_min'] as num?)?.toDouble() ?? 0.0,
      tempMax: (main['temp_max'] as num?)?.toDouble() ?? 0.0,
      weatherMain: weather['main'] ?? 'Clear',
      description: weather['description'] ?? '',
      iconCode: weather['icon'] ?? '01d',
      humidity: main['humidity'] ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
