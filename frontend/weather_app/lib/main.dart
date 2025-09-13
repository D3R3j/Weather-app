import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  double? _temp;
  int? _humidity;
  String? _description;
  bool _isLoading = false;
  String? _error;

  Gradient _getBackgroundGradient(String? description) {
    if (description == null) {
      return const LinearGradient(
        colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }

    final desc = description.toLowerCase();
    if (desc.contains('clear')) {
      return const LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFFFA726)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('cloud')) {
      return const LinearGradient(
        colors: [Color(0xFF90A4AE), Color(0xFF607D8B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('rain') || desc.contains('shower')) {
      return const LinearGradient(
        colors: [Color(0xFF64B5F6), Color(0xFF2196F3)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('snow')) {
      return const LinearGradient(
        colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('thunderstorm')) {
      return const LinearGradient(
        colors: [Color(0xFF212121), Color(0xFF37474F)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else {
      return const LinearGradient(
        colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
  }

  Widget _getWeatherIcon(String? description) {
    if (description == null)
      return const Icon(Icons.sunny, size: 80, color: Colors.yellow);

    final desc = description.toLowerCase();
    if (desc.contains('clear')) {
      return const Icon(Icons.sunny, size: 80, color: Colors.yellow);
    } else if (desc.contains('cloud')) {
      return const Icon(Icons.cloud, size: 80, color: Colors.grey);
    } else if (desc.contains('rain') || desc.contains('shower')) {
      return const Icon(Icons.grain, size: 80, color: Colors.blue);
    } else if (desc.contains('snow')) {
      return const Icon(Icons.shop, size: 80, color: Colors.blue);
    } else if (desc.contains('thunderstorm')) {
      return const Icon(Icons.bolt, size: 80, color: Colors.blue);
    } else {
      return const Icon(Icons.sunny, size: 80, color: Colors.yellow);
    }
  }

  Widget _buildWeatherCard() {
    return FadeTransition(
      opacity: _temp != null
          ? const AlwaysStoppedAnimation(1.0)
          : const AlwaysStoppedAnimation(0.0),
      child: ScaleTransition(
        scale: _temp != null
            ? const AlwaysStoppedAnimation(1.0)
            : const AlwaysStoppedAnimation(0.8),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _getWeatherIcon(_description),
              const SizedBox(height: 20),
              Text(
                '${_temp!.round()}°C',
                style: const TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _description ?? '',
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.water_drop, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    '$_humidity%',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.blue,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchWeather() async {
    setState(() => _isLoading = true);
    final city = _cityController.text.trim();

    try {
      final response = await http.get(
        Uri.parse('http://localhost:8081/weather?city=$city'),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);

          // Явное преобразование типов
          final temp = data['temp'];
          final humidity = data['humidity'];

          // Проверяем, что все поля существуют и имеют правильные типы
          if (data.containsKey('temp') &&
              data.containsKey('humidity') &&
              data.containsKey('description') &&
              temp is num &&
              humidity is num) {
            setState(() {
              _temp = temp.toDouble(); // Обязательное преобразование к double
              _humidity = humidity.toInt(); // Если humidity целое
              _description = data['description'];
              _error = null;
            });
          } else {
            setState(() => _error = 'Invalid response format');
          }
        } catch (e) {
          setState(() => _error = 'Error parsing response: $e');
        }
      } else {
        // Обработка ошибок сервера
        try {
          final errorData = json.decode(response.body);
          setState(() => _error = 'Server error: ${errorData['error']}');
        } catch (e) {
          setState(() => _error = 'Server error: ${response.statusCode}');
        }
      }
    } catch (e) {
      setState(() => _error = 'Network error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: _getBackgroundGradient(_description),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      hintText: 'Enter city name',
                      hintStyle: const TextStyle(color: Colors.grey),
                      suffixIcon: const Icon(Icons.search, color: Colors.blue),
                    ),
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _fetchWeather,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                      shadowColor: Colors.blue.withOpacity(0.3),
                    ),
                    child: const Text(
                      'Get Weather',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_isLoading)
                    const CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                  if (_temp != null) _buildWeatherCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
