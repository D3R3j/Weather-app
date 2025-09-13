import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        scaffoldBackgroundColor: Colors.transparent,
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
      ),
      home: const WeatherScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();

  String _currentCity = 'Your City';
  double? _temp;
  int? _humidity;
  String? _description;
  bool _isLoading = false;
  String? _error;

  late final AnimationController _animController;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Gradient _getBackgroundGradient(String? description) {
    if (description == null) {
      return const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF0B3A66)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }

    final desc = description.toLowerCase();
    if (desc.contains('clear')) {
      return const LinearGradient(
        colors: [Color(0xFFFFCF67), Color(0xFFFF6B6B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('cloud')) {
      return const LinearGradient(
        colors: [Color(0xFFB0BEC5), Color(0xFF455A64)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('rain') || desc.contains('shower')) {
      return const LinearGradient(
        colors: [Color(0xFF90CAF9), Color(0xFF1976D2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (desc.contains('snow')) {
      return const LinearGradient(
        colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else {
      return const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF0B3A66)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
  }

  IconData _iconForDescription(String? description) {
    if (description == null) return Icons.wb_sunny;
    final desc = description.toLowerCase();
    if (desc.contains('clear')) return Icons.wb_sunny;
    if (desc.contains('cloud')) return Icons.cloud;
    if (desc.contains('rain') || desc.contains('shower')) return Icons.umbrella;
    if (desc.contains('snow')) return Icons.ac_unit;
    if (desc.contains('thunder')) return Icons.flash_on;
    return Icons.wb_sunny;
  }

  Color _iconColor(String? description) {
    if (description == null) return Colors.yellow.shade600;
    final desc = description.toLowerCase();
    if (desc.contains('clear')) return Colors.yellow.shade600;
    if (desc.contains('cloud')) return Colors.grey.shade700;
    if (desc.contains('rain') || desc.contains('shower'))
      return Colors.blue.shade400;
    if (desc.contains('snow')) return Colors.blue.shade200;
    if (desc.contains('thunder')) return Colors.deepPurple.shade300;
    return Colors.yellow.shade600;
  }

  Future<void> _onCitySubmitted(String city) async {
    if (city.trim().isEmpty) return;
    setState(() {
      _currentCity = city.trim();
      _error = null;
    });
    await _fetchWeatherForCity(_currentCity);
    FocusScope.of(context).unfocus();
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _fetchWeatherForCity(String city) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse(
          'http://localhost:8081/weather?city=${Uri.encodeComponent(city)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final temp = data['temp'];
        final humidity = data['humidity'];
        final description = data['description'];

        if (temp is num && humidity is num && description is String) {
          _animController.forward(from: 0.0);
          setState(() {
            _temp = temp.toDouble();
            _humidity = humidity.toInt();
            _description = description;
            _error = null;
          });
        } else {
          setState(() => _error = 'Invalid response format');
        }
      } else {
        try {
          final err = json.decode(response.body);
          setState(
            () =>
                _error = 'Server error: ${err['error'] ?? response.statusCode}',
          );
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

  void _showCitySearchModal() {
    _cityController.text = _currentCity == 'Your City' ? '' : _currentCity;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: _buildSearchSheet(),
      ),
    );
  }

  Widget _buildSearchSheet() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Search City',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityController,
              textInputAction: TextInputAction.search,
              onSubmitted: _onCitySubmitted,
              decoration: InputDecoration(
                hintText: 'Enter city name',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Отмена'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _onCitySubmitted(_cityController.text),
                    child: const Text('Подтвердить'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(Icons.menu),
            color: Colors.white,
            tooltip: 'Menu',
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _showCitySearchModal,
            icon: const Icon(Icons.search),
            color: Colors.white,
            tooltip: 'Search city',
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard() {
    final icon = _iconForDescription(_description);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      child: _temp == null
          ? SizedBox(
              key: const ValueKey('empty'),
              width: double.infinity,
              height: 260,
            )
          : Container(
              key: ValueKey('card_${_temp}_${_humidity}_${_description}'),
              constraints: const BoxConstraints(minHeight: 240, maxWidth: 520),
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 30,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ScaleTransition(
                            scale: Tween(begin: 0.8, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _animController,
                                curve: Curves.elasticOut,
                              ),
                            ),
                            child: Icon(
                              icon,
                              size: 68,
                              color: _iconColor(_description),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 600),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                                child: Text(_description ?? ''),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Humidity: ${_humidity ?? '--'}%',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: _temp ?? 0),
                        duration: const Duration(milliseconds: 900),
                        builder: (context, value, child) {
                          return Text(
                            '${value.round()}°C',
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            onPressed: () => _fetchWeatherForCity(_currentCity),
                            icon: const Icon(Icons.refresh),
                            tooltip: 'Refresh',
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Feature coming soon'),
                                ),
                              );
                            },
                            icon: const Icon(Icons.more_horiz),
                            tooltip: 'More',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _getBackgroundGradient(_description);
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              const ListTile(
                leading: Icon(Icons.settings),
                title: Text('Settings'),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('About'),
              ),
              ListTile(
                leading: const Icon(Icons.location_on),
                title: const Text('Set current location (mock)'),
                onTap: () {
                  setState(() {
                    _currentCity = 'Amsterdam';
                  });
                  Navigator.pop(context);
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Close'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(gradient: gradient),
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Weather in',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 500),
                                child: Text(
                                  _currentCity,
                                  key: ValueKey(_currentCity),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildWeatherCard(),
                        const SizedBox(height: 18),
                        if (_isLoading)
                          const CircularProgressIndicator(color: Colors.white)
                        else if (_error != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: const TextStyle(color: Colors.white),
                            ),
                          )
                        else if (_temp == null)
                          FilledButton(
                            onPressed: _showCitySearchModal,
                            child: const Text('Search city to get weather'),
                          ),
                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
