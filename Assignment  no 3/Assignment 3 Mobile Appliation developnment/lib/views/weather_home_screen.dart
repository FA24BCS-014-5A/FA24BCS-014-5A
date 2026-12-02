import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../constants/api_constants.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/weather_service.dart';
import '../widgets/weather_detail_card.dart';
import '../widgets/forecast_item.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({super.key});

  @override
  State<WeatherHomeScreen> createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _currentWeather;
  List<ForecastItem> _forecastList = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData(ApiConstants.defaultCity);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeatherData(String city) async {
    if (city.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final weather = await _weatherService.fetchCurrentWeather(city);
      final forecast = await _weatherService.fetchWeatherForecast(city);

      setState(() {
        _currentWeather = weather;
        _forecastList = forecast;
        _isLoading = false;
      });
    } on WeatherException catch (e) {
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred. Please try again.';
        _isLoading = false;
      });
    }
  }

  List<Color> _getThemeGradient(String? condition) {
    if (condition == null) {
      return [const Color(0xFF1E3C72), const Color(0xFF2A5298)];
    }
    switch (condition.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF2980B9), const Color(0xFF6DD5FA)];
      case 'clouds':
        return [const Color(0xFF373B44), const Color(0xFF4286F4)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF2C3E50), const Color(0xFF000000)];
      case 'thunderstorm':
        return [const Color(0xFF1F1C2C), const Color(0xFF928DAB)];
      case 'snow':
        return [const Color(0xFF83A4D4), const Color(0xFFB6FBFF)];
      case 'mist':
      case 'fog':
      case 'haze':
        return [const Color(0xFF606C88), const Color(0xFF3F4C6B)];
      default:
        return [const Color(0xFF1E3C72), const Color(0xFF2A5298)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _getThemeGradient(_currentWeather?.weatherMain);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Search Header Component
              _buildSearchBar(),

              // Main Body Content
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _fetchWeatherData(
                    _currentWeather?.cityName ?? ApiConstants.defaultCity,
                  ),
                  color: Colors.white,
                  backgroundColor: Colors.blueAccent,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: _buildContent(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.white70),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search city (e.g. Islamabad, London)...',
                hintStyle: TextStyle(color: Colors.white60),
                border: InputBorder.none,
              ),
              onSubmitted: (query) => _fetchWeatherData(query),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, color: Colors.white70, size: 20),
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
            ),
          IconButton(
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            onPressed: () => _fetchWeatherData(_searchController.text),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const SizedBox(
        height: 450,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpinKitDoubleBounce(color: Colors.white, size: 60.0),
              SizedBox(height: 16),
              Text(
                'Fetching live weather data...',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return SizedBox(
        height: 450,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_rounded, color: Colors.orangeAccent, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Weather Data Error',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => _fetchWeatherData(
                    _searchController.text.isNotEmpty
                        ? _searchController.text
                        : ApiConstants.defaultCity,
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_currentWeather == null) {
      return const SizedBox.shrink();
    }

    final weather = _currentWeather!;
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(weather.dateTime);
    final sunriseTime = DateFormat('h:mm a').format(weather.sunrise);
    final sunsetTime = DateFormat('h:mm a').format(weather.sunset);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),

        // City Name & Country
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 24),
            const SizedBox(width: 6),
            Text(
              '${weather.cityName}${weather.country.isNotEmpty ? ', ${weather.country}' : ''}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        // Date String
        Text(
          formattedDate,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),

        const SizedBox(height: 20),

        // Weather Icon & Temperature Main Display
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.network(
              ApiConstants.getIconUrl(weather.iconCode),
              width: 110,
              height: 110,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.wb_sunny, color: Colors.amber, size: 80),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.round()}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 68,
                    fontWeight: FontWeight.bold,
                    height: 1.0,
                  ),
                ),
                Text(
                  weather.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Feels like ${weather.feelsLike.round()}°C',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Detailed Metrics Grid (2x3)
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            WeatherDetailCard(
              icon: Icons.water_drop_outlined,
              label: 'Humidity',
              value: '${weather.humidity}%',
            ),
            WeatherDetailCard(
              icon: Icons.air,
              label: 'Wind Speed',
              value: '${weather.windSpeed} m/s',
            ),
            WeatherDetailCard(
              icon: Icons.speed,
              label: 'Pressure',
              value: '${weather.pressure} hPa',
            ),
            WeatherDetailCard(
              icon: Icons.thermostat_outlined,
              label: 'Min / Max',
              value: '${weather.tempMin.round()}° / ${weather.tempMax.round()}°',
            ),
            WeatherDetailCard(
              icon: Icons.wb_sunny_outlined,
              label: 'Sunrise',
              value: sunriseTime,
            ),
            WeatherDetailCard(
              icon: Icons.nights_stay_outlined,
              label: 'Sunset',
              value: sunsetTime,
            ),
          ],
        ),

        const SizedBox(height: 28),

        // Forecast Section Header
        if (_forecastList.isNotEmpty) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Upcoming Hourly Forecast',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _forecastList.length > 10 ? 10 : _forecastList.length,
              itemBuilder: (context, index) {
                return ForecastCard(forecast: _forecastList[index]);
              },
            ),
          ),
        ],

        const SizedBox(height: 20),
      ],
    );
  }
}
