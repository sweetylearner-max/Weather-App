import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WeatherHome(),
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({super.key});

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends State<WeatherHome> {
  final TextEditingController _controller = TextEditingController();

  String city = "Chennai";
  String description = "";
  String weatherMain = "";
  double temperature = 0.0;
  double feelsLike = 0.0;
  int humidity = 0;
  double windSpeed = 0.0;
  bool loading = true;
  bool hasError = false;

  final String apiKey = "59fd13474354a53592c9ce584649d8e3";

  @override
  void initState() {
    super.initState();
    fetchWeather(city);
  }

  Future<void> fetchWeather(String cityName) async {
    setState(() {
      loading = true;
      hasError = false;
    });

    try {
      final url =
          "https://api.openweathermap.org/data/2.5/weather?q=$cityName&units=metric&appid=$apiKey";

      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          city = data["name"];
          description = data["weather"][0]["description"];
          weatherMain = data["weather"][0]["main"];
          temperature = (data["main"]["temp"] as num).toDouble();
          feelsLike = (data["main"]["feels_like"] as num).toDouble();
          humidity = data["main"]["humidity"];
          windSpeed = (data["wind"]["speed"] as num).toDouble();
          loading = false;
        });
      } else {
        setState(() {
          hasError = true;
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        loading = false;
      });
    }
  }

  IconData getWeatherIcon() {
    switch (weatherMain.toLowerCase()) {
      case "clear":
        return Icons.wb_sunny_rounded;
      case "clouds":
        return Icons.cloud_rounded;
      case "rain":
        return Icons.grain;
      case "drizzle":
        return Icons.water_drop;
      case "thunderstorm":
        return Icons.flash_on_rounded;
      case "snow":
        return Icons.ac_unit_rounded;
      case "mist":
      case "haze":
      case "fog":
        return Icons.blur_on;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }

  List<Color> getGradientColors() {
    switch (weatherMain.toLowerCase()) {
      case "clear":
        return [const Color(0xFFFF9500), const Color(0xFFFFD700)];
      case "clouds":
        return [const Color(0xFF4B6CB7), const Color(0xFF7F8FA6)];
      case "rain":
      case "drizzle":
        return [const Color(0xFF1C3A5E), const Color(0xFF2980B9)];
      case "thunderstorm":
        return [const Color(0xFF1A1A2E), const Color(0xFF16213E)];
      case "snow":
        return [const Color(0xFF83A4D4), const Color(0xFFB6FBFF)];
      default:
        return [const Color(0xFF1FA2FF), const Color(0xFF12D8FA)];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 800),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: getGradientColors(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      const Icon(Icons.search, color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: "Search city...",
                            hintStyle: TextStyle(color: Colors.white60),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (value) {
                            if (value.trim().isNotEmpty) {
                              fetchWeather(value.trim());
                              _controller.clear();
                            }
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded,
                            color: Colors.white),
                        onPressed: () => fetchWeather(city),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Main Weather Content
                if (loading)
                  const CircularProgressIndicator(color: Colors.white)
                else if (hasError)
                  Column(
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.white, size: 60),
                      const SizedBox(height: 12),
                      const Text(
                        "City not found!\nPlease try again.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      // City Name
                      Text(
                        city,
                        style: const TextStyle(
                          fontSize: 36,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Text(
                        description.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Animated Weather Icon
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Container(
                          key: ValueKey(weatherMain),
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.15),
                          ),
                          child: Icon(
                            getWeatherIcon(),
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Temperature
                      Text(
                        "${temperature.toStringAsFixed(1)}°C",
                        style: const TextStyle(
                          fontSize: 72,
                          color: Colors.white,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -2,
                        ),
                      ),

                      Text(
                        "Feels like ${feelsLike.toStringAsFixed(1)}°C",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Stats Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statItem(
                                Icons.water_drop_outlined, "$humidity%", "Humidity"),
                            _divider(),
                            _statItem(Icons.air, "${windSpeed.toStringAsFixed(1)} m/s",
                                "Wind"),
                            _divider(),
                            _statItem(Icons.thermostat_outlined,
                                "${feelsLike.toStringAsFixed(0)}°", "Feels Like"),
                          ],
                        ),
                      ),
                    ],
                  ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 26),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 50, color: Colors.white24);
  }
}