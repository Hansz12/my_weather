import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final String apiKey = "399906d714be33d65983a95114beac56";
  final TextEditingController _cityController =
  TextEditingController(text: "Kuala Lumpur");

  bool isLoading = false;

  String city = "";
  String condition = "";
  double temp = 0;
  int humidity = 0;
  double wind = 0;

  List<Map<String, dynamic>> dailyForecast = [];
  List<Map<String, dynamic>> hourlyForecast = [];

  @override
  void initState() {
    super.initState();
    fetchWeather("Kuala Lumpur");
  }

  /* ================= ERROR ================= */

  void _error(String msg) {
    setState(() => isLoading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  /* ================= FETCH WEATHER ================= */

  Future<void> fetchWeather(String cityName) async {
    if (cityName.trim().isEmpty) {
      _error("Please enter a city name");
      return;
    }

    setState(() => isLoading = true);

    final currentUrl = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&units=metric&appid=$apiKey");
    final forecastUrl = Uri.parse(
        "https://api.openweathermap.org/data/2.5/forecast?q=$cityName&units=metric&appid=$apiKey");

    try {
      final currentRes = await http.get(currentUrl);
      final forecastRes = await http.get(forecastUrl);

      if (currentRes.statusCode == 200 && forecastRes.statusCode == 200) {
        final currentData = jsonDecode(currentRes.body);
        final forecastData = jsonDecode(forecastRes.body);

        setState(() {
          city = currentData['name'];
          temp = (currentData['main']['temp'] as num).toDouble();
          condition = currentData['weather'][0]['main'];
          humidity = (currentData['main']['humidity'] as num).toInt();
          wind = (currentData['wind']['speed'] as num).toDouble();

          dailyForecast = _extractDailyForecast(forecastData['list']);
          hourlyForecast = _extractHourlyForecast(forecastData['list']);
          isLoading = false;
        });
      } else {
        _error("City not found");
      }
    } catch (_) {
      _error("Network error");
    }
  }

  /* ================= DAILY ================= */

  List<Map<String, dynamic>> _extractDailyForecast(List list) {
    final Map<String, Map<String, dynamic>> days = {};

    for (var item in list) {
      final dt = DateTime.parse(item['dt_txt']);
      final key = DateFormat('yyyy-MM-dd').format(dt);

      if (!days.containsKey(key)) {
        days[key] = {
          'day': DateFormat('EEE').format(dt),
          'temp': (item['main']['temp'] as num).toDouble(),
          'condition': item['weather'][0]['main'],
          'humidity': (item['main']['humidity'] as num).toInt(),
          'wind': (item['wind']['speed'] as num).toDouble(),
        };
      }
    }
    return days.values.take(7).toList();
  }

  /* ================= HOURLY ================= */

  List<Map<String, dynamic>> _extractHourlyForecast(List list) {
    return list.take(8).map((item) {
      final dt = DateTime.parse(item['dt_txt']);
      return {
        'time': DateFormat('HH:mm').format(dt),
        'temp': (item['main']['temp'] as num).toDouble(),
        'condition': item['weather'][0]['main'],
        'humidity': (item['main']['humidity'] as num).toInt(),
        'wind': (item['wind']['speed'] as num).toDouble(),
      };
    }).toList();
  }

  /* ================= ICON ================= */

  IconData _icon(String cond) {
    switch (cond.toLowerCase()) {
      case "rain":
      case "drizzle":
        return Icons.cloudy_snowing;
      case "thunderstorm":
        return Icons.flash_on;
      case "clouds":
        return Icons.cloud;
      case "clear":
        return Icons.wb_sunny;
      default:
        return Icons.wb_cloudy;
    }
  }

  /* ================= WEATHER ALERT ================= */

  ({String title, String message, IconData icon, Color color}) weatherAlert() {
    final c = condition.toLowerCase();

    // 🚨 Severe Weather: Thunderstorm or Extreme Wind
    if (c.contains("thunder") || wind >= 12) {
      return (
      title: "Severe Weather Alert",
      message:
      "Severe weather conditions detected. Stay indoors and avoid travel.",
      icon: Icons.warning_amber_rounded,
      color: Colors.redAccent
      );
    }

    // ⚠️ Heavy Rain + Strong Wind
    if (c.contains("rain") && wind >= 8) {
      return (
      title: "Travel Advisory",
      message:
      "Heavy rain with strong wind. Drive carefully and stay alert.",
      icon: Icons.directions_car,
      color: Colors.orangeAccent
      );
    }

    // 🌫 High Humidity + Warm Temperature
    if (humidity >= 80 && temp >= 30) {
      return (
      title: "Heat & Humidity Advisory",
      message:
      "High humidity and temperature detected. Stay hydrated.",
      icon: Icons.thermostat,
      color: Colors.deepOrangeAccent
      );
    }

    // ❄️ Cold Temperature Warning
    if (temp <= 10) {
      return (
      title: "Cold Weather Advisory",
      message:
      "Low temperature detected. Wear warm clothing.",
      icon: Icons.ac_unit,
      color: Colors.lightBlueAccent
      );
    }

    // ✅ Normal / Stable Weather
    return (
    title: "Weather Status",
    message: "Weather conditions are stable today.",
    icon: Icons.verified,
    color: Colors.greenAccent
    );
  }


  /* ================= HERO CARD ================= */

  Widget _heroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF2E6CF6), Color(0xFF4FA3FF)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(city,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 6),
            Text("${temp.toStringAsFixed(1)}°C",
                style: const TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            Text(condition,
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 6),
            Text(
              "Humidity $humidity% • Wind ${wind.toStringAsFixed(1)} m/s",
              style: const TextStyle(
                  color: Colors.white70, fontSize: 12),
            ),
          ]),
          Icon(_icon(condition), size: 70, color: Colors.white),
        ],
      ),
    );
  }

  /* ================= DETAIL MODAL ================= */

  void _showDetail(String title, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title,
              style:
              const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Icon(_icon(data['condition']), size: 60),
          Text("${data['temp']}°C",
              style:
              const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
          Text("Humidity: ${data['humidity']}%"),
          Text("Wind: ${data['wind']} m/s"),
        ]),
      ),
    );
  }

  /* ================= TEMP TREND ================= */

  Widget _temperatureTrend() {
    if (dailyForecast.isEmpty) return const SizedBox();

    final temps =
    dailyForecast.map((e) => e['temp'] as double).toList();

    final minTemp = temps.reduce((a, b) => a < b ? a : b);
    final maxTemp = temps.reduce((a, b) => a > b ? a : b);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: dailyForecast.map((day) {
        final t = day['temp'] as double;

        // Normalize value (0.2 min so bar never disappear)
        final normalized =
            (t - minTemp) / ((maxTemp - minTemp) == 0 ? 1 : (maxTemp - minTemp));
        final barHeight = 30 + (normalized * 90); // min 30, max 120

        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                "${t.toStringAsFixed(0)}°",
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                height: barHeight,
                width: 14,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xFF4FA3FF),
                      Color(0xFF2E6CF6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                day['day'],
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }



  /* ================= UI ================= */

  @override
  Widget build(BuildContext context) {
    final alert = weatherAlert();

    return Scaffold(
      backgroundColor: const Color(0xFF0B1220),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: _cityController,
              onSubmitted: fetchWeather,
              decoration: const InputDecoration(
                hintText: "Search city",
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 20),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              _heroCard(),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: alert.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Icon(alert.icon, color: alert.color),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(alert.title,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: alert.color)),
                            Text(alert.message,
                                style: const TextStyle(fontSize: 13)),
                          ]))
                ]),
              ),

              const SizedBox(height: 25),

              const Text("Hourly Forecast",
                  style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: hourlyForecast.length,
                  itemBuilder: (_, i) {
                    final h = hourlyForecast[i];
                    return GestureDetector(
                      onTap: () => _showDetail("Hour ${h['time']}", h),
                      child: Container(
                        width: 80,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(h['time']),
                              Icon(_icon(h['condition'])),
                              Text("${h['temp'].toStringAsFixed(0)}°"),
                            ]),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              const Text("7-Day Forecast",
                  style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),

              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: dailyForecast.length,
                  itemBuilder: (_, i) {
                    final d = dailyForecast[i];
                    return GestureDetector(
                      onTap: () => _showDetail(d['day'], d),
                      child: Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(d['day']),
                              Icon(_icon(d['condition']),
                                  color: Colors.blueAccent),
                              Text(
                                  "${(d['temp'] as double).toStringAsFixed(0)}°"),
                            ]),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              const Text("Temperature Trend",
                  style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              SizedBox(height: 190, child: _temperatureTrend()),
            ]
          ]),
        ),
      ),
    );
  }
}
