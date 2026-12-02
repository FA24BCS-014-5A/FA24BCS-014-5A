class ApiConstants {
  // Base URL for OpenWeatherMap 2.5 API
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // OpenWeatherMap API key provided by user
  static const String apiKey = '822980ee57f825557f75f43d028ac373';

  // Default city loaded when app starts
  static const String defaultCity = 'Lahore';

  // Temperature unit ('metric' for Celsius)
  static const String unit = 'metric';

  // Weather Icon Base URL
  static String getIconUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@4x.png';
  }
}
