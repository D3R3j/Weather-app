import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  void setTheme(ThemeMode mode) {
    setState(() => _themeMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _themeMode,
      locale: _locale,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: WeatherScreen(onLocaleChange: setLocale, onThemeChange: setTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WeatherScreen extends StatefulWidget {
  final Function(Locale)? onLocaleChange;
  final Function(ThemeMode)? onThemeChange;

  const WeatherScreen({super.key, this.onLocaleChange, this.onThemeChange});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final Random _random = Random();

  String _currentCity = '';
  double? _temp;
  double? _tempCelsius;
  int? _weatherCode;
  bool _isLoading = false;
  String? _error;
  bool _showMoreDetails = false;
  Map<String, dynamic> _extraWeather = {};
  List<Map<String, dynamic>> _forecast = [];
  List<String> _favoriteCities = [];
  List<String> _recentCities = [];
  bool _showFahrenheit = false;
  bool _notificationsEnabled = false;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _loadFavorites();
    _loadSettings();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _favoriteCities = prefs.getStringList('favorites') ?? [];
      _recentCities = prefs.getStringList('recent') ?? [];
    });
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('favorites', _favoriteCities);
  }

  Future<void> _saveRecent() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList('recent', _recentCities);
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _showFahrenheit = prefs.getBool('showFahrenheit') ?? false;
      _notificationsEnabled = prefs.getBool('notifications') ?? false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('showFahrenheit', _showFahrenheit);
    prefs.setBool('notifications', _notificationsEnabled);
  }

  double responsiveSize(double size) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final scale = sqrt(width * height) / sqrt(400 * 800);
    return size * scale;
  }

  String cityInPrepositional(String city) {
    if (city.isEmpty) return city;
    final lower = city.toLowerCase();
    if (lower.endsWith('а') || lower.endsWith('я') || lower.endsWith('ь')) {
      return city.substring(0, city.length - 1) + 'е';
    } else if (lower.endsWith('о') ||
        lower.endsWith('е') ||
        lower.endsWith('и') ||
        lower.endsWith('ы')) {
      return city;
    } else {
      return city + 'е';
    }
  }

  Gradient _getBackgroundGradientFromCode(int? code) {
    if (code == null)
      return const LinearGradient(
        colors: [Color(0xFF87CEEB), Color(0xFF4682B4)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    if (code <= 1)
      return const LinearGradient(
        colors: [Color(0xFFFFCF67), Color(0xFFFF6B6B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    if (code <= 3)
      return const LinearGradient(
        colors: [Color(0xFFB0BEC5), Color(0xFF455A64)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82)) {
      return const LinearGradient(
        colors: [Color(0xFF90CAF9), Color(0xFF1976D2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) {
      return const LinearGradient(
        colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
    if (code >= 95)
      return const LinearGradient(
        colors: [Color(0xFF4A148C), Color(0xFF880E4F)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    if (code == 45 || code == 48)
      return const LinearGradient(
        colors: [Color(0xFF78909C), Color(0xFF455A64)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    return const LinearGradient(
      colors: [Color(0xFF87CEEB), Color(0xFF4682B4)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }

  IconData _iconForWeatherCode(int? code) {
    if (code == null) return Icons.wb_sunny;
    if (code <= 1) return Icons.wb_sunny;
    if (code <= 3) return Icons.cloud;
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82))
      return Icons.umbrella;
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86))
      return Icons.ac_unit;
    if (code >= 95) return Icons.flash_on;
    if (code == 45 || code == 48) return Icons.cloud_queue;
    return Icons.wb_sunny;
  }

  Color _iconColorFromCode(int? code) {
    if (code == null) return Colors.yellow.shade600;
    if (code <= 1) return Colors.yellow.shade600;
    if (code <= 3) return Colors.grey.shade700;
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82))
      return Colors.blue.shade400;
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86))
      return Colors.blue.shade200;
    if (code >= 95) return Colors.deepPurple.shade300;
    if (code == 45 || code == 48) return Colors.grey.shade500;
    return Colors.yellow.shade600;
  }

  String _localizedDescription(int? code) {
    if (code == null) return S.of(context).unknown;
    switch (code) {
      case 0:
        return S.of(context).clearSky;
      case 1:
        return S.of(context).mainlyClear;
      case 2:
        return S.of(context).partlyCloudy;
      case 3:
        return S.of(context).overcast;
      case 45:
        return S.of(context).fog;
      case 48:
        return S.of(context).rimeFog;
      case 51:
        return S.of(context).drizzleLight;
      case 53:
        return S.of(context).drizzleModerate;
      case 55:
        return S.of(context).drizzleDense;
      case 56:
        return S.of(context).freezingDrizzleLight;
      case 57:
        return S.of(context).freezingDrizzleDense;
      case 61:
        return S.of(context).rainSlight;
      case 63:
        return S.of(context).rainModerate;
      case 65:
        return S.of(context).rainHeavy;
      case 66:
        return S.of(context).freezingRainLight;
      case 67:
        return S.of(context).freezingRainHeavy;
      case 71:
        return S.of(context).snowSlight;
      case 73:
        return S.of(context).snowModerate;
      case 75:
        return S.of(context).snowHeavy;
      case 77:
        return S.of(context).snowGrains;
      case 80:
        return S.of(context).rainShowerSlight;
      case 81:
        return S.of(context).rainShowerModerate;
      case 82:
        return S.of(context).rainShowerViolent;
      case 85:
        return S.of(context).snowShowerSlight;
      case 86:
        return S.of(context).snowShowerHeavy;
      case 95:
        return S.of(context).thunderstorm;
      case 96:
        return S.of(context).thunderstormHailLight;
      case 99:
        return S.of(context).thunderstormHailHeavy;
      default:
        return S.of(context).unknown;
    }
  }

  double _celsiusToFahrenheit(double c) => (c * 9 / 5) + 32;
  double _fahrenheitToCelsius(double f) => (f - 32) * 5 / 9;

  Future<void> _onCitySubmitted(String city) async {
    if (city.trim().isEmpty) return;

    final formattedCity = city.trim();
    final capitalizedCity =
        formattedCity[0].toUpperCase() +
        (formattedCity.length > 1 ? formattedCity.substring(1) : '');

    setState(() {
      _currentCity = capitalizedCity;
      _error = null;
      if (!_recentCities.contains(capitalizedCity)) {
        _recentCities.insert(0, capitalizedCity);
        if (_recentCities.length > 10) _recentCities.removeLast();
        _saveRecent();
      }
    });

    await _fetchWeatherForCity(capitalizedCity);
    FocusScope.of(context).unfocus();
  }

  Future<void> _fetchWeatherForCity(String city) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse(
          'http://127.0.0.1:8081/weather?city=${Uri.encodeComponent(city)}',
        ),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final temp = (data['temp'] as num).toDouble();
        final weatherCode = data['weather_code'] as int?;
        final extra = Map<String, dynamic>.from(data['extra'] ?? {});
        final forecastData = (data['forecast'] as List<dynamic>? ?? [])
            .map((f) => Map<String, dynamic>.from(f))
            .toList();

        setState(() {
          _tempCelsius = temp;
          _temp = _showFahrenheit ? _celsiusToFahrenheit(temp) : temp;
          _weatherCode = weatherCode;
          _extraWeather = {
            'wind_speed': extra['wind_speed'],
            'pressure': extra['pressure'],
            'clouds': extra['clouds'],
            'humidity': extra['humidity'],
          };
          _forecast = forecastData.map((f) {
            final t = (f['temp'] as num).toDouble();
            final code = f['weather_code'] as int?;
            return {
              'date': f['date'],
              'tempC': t,
              'temp': _showFahrenheit ? _celsiusToFahrenheit(t) : t,
              'weather_code': code ?? 0,
            };
          }).toList();

          _error = null;
          _showMoreDetails = false;
        });
      } else {
        setState(
          () => _error = '${S.of(context).serverError}: ${response.statusCode}',
        );
      }
    } catch (e) {
      setState(() => _error = '${S.of(context).networkError}: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleTemperatureUnit(bool value) {
    setState(() {
      _showFahrenheit = value;
      if (_tempCelsius != null) {
        _temp = _showFahrenheit
            ? _celsiusToFahrenheit(_tempCelsius!)
            : _tempCelsius;
      }
      _forecast = _forecast.map((f) {
        final t = f['tempC'] as double;
        f['temp'] = _showFahrenheit ? _celsiusToFahrenheit(t) : t;
        return f;
      }).toList();
      _saveSettings();
    });
  }

  Widget _buildForecast() {
    if (_forecast.isEmpty) return const SizedBox();
    return Column(
      children: _forecast.map((f) {
        final date = DateTime.fromMillisecondsSinceEpoch(f['date'] * 1000);
        final temp = (f['temp'] as num).toDouble();
        final code = f['weather_code'] as int?;

        return Card(
          color: Colors.white.withOpacity(0.2),
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: Icon(
              _iconForWeatherCode(code),
              color: _iconColorFromCode(code),
            ),
            title: Text(
              '${temp.toStringAsFixed(1)}${_showFahrenheit ? '°F' : '°C'} - ${_localizedDescription(code)}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            subtitle: Text(
              '${date.day}.${date.month}.${date.year}',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWeatherCard() {
    if (_temp == null) return const SizedBox();
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) =>
          Opacity(opacity: _animController.value, child: child),
      child: Container(
        padding: EdgeInsets.all(responsiveSize(20)),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(responsiveSize(20)),
        ),
        child: Column(
          children: [
            Icon(
              _iconForWeatherCode(_weatherCode),
              color: _iconColorFromCode(_weatherCode),
              size: responsiveSize(64),
            ),
            SizedBox(height: responsiveSize(8)),
            Text(
              '${_temp?.toStringAsFixed(1)}${_showFahrenheit ? '°F' : '°C'}',
              style: TextStyle(
                color: Colors.white,
                fontSize: responsiveSize(42),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: responsiveSize(4)),
            Text(
              _localizedDescription(_weatherCode),
              style: TextStyle(
                color: Colors.white70,
                fontSize: responsiveSize(18),
              ),
            ),
            SizedBox(height: responsiveSize(16)),
            if (_extraWeather.isNotEmpty)
              FilledButton(
                onPressed: () =>
                    setState(() => _showMoreDetails = !_showMoreDetails),
                child: Text(
                  _showMoreDetails ? S.of(context).less : S.of(context).more,
                ),
              ),
            if (_showMoreDetails) _buildExtraInfo(),
            SizedBox(height: responsiveSize(12)),
            ElevatedButton.icon(
              onPressed: () {
                if (_currentCity.isEmpty) return;

                setState(() {
                  if (_favoriteCities.contains(_currentCity)) {
                    _favoriteCities.remove(_currentCity);
                  } else {
                    _favoriteCities.add(_currentCity);
                  }
                  _saveFavorites();
                });
              },
              icon: const Icon(Icons.star),
              label: Text(
                _favoriteCities.contains(_currentCity)
                    ? S.of(context).removeFromFavorites
                    : S.of(context).addToFavorites,
              ),
            ),
            const SizedBox(height: 16),
            _buildForecast(),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraInfo() {
    return Container(
      margin: EdgeInsets.only(top: responsiveSize(12)),
      padding: EdgeInsets.all(responsiveSize(12)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '${S.of(context).windSpeed}: ${_extraWeather['wind_speed']} м/с',
            style: TextStyle(color: Colors.white, fontSize: responsiveSize(16)),
          ),
          Text(
            '${S.of(context).pressure}: ${_extraWeather['pressure']} гПа',
            style: TextStyle(color: Colors.white, fontSize: responsiveSize(16)),
          ),
          Text(
            '${S.of(context).cloudiness}: ${_extraWeather['clouds']}%',
            style: TextStyle(color: Colors.white, fontSize: responsiveSize(16)),
          ),
          Text(
            '${S.of(context).humidity}: ${_extraWeather['humidity']}%',
            style: TextStyle(color: Colors.white, fontSize: responsiveSize(16)),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(S.of(context).changeLanguage),
              onTap: () {
                final newLocale =
                    Localizations.localeOf(context).languageCode == 'en'
                    ? const Locale('ru')
                    : const Locale('en');
                widget.onLocaleChange?.call(newLocale);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6),
              title: Text(S.of(context).toggleTheme),
              onTap: () {
                widget.onThemeChange?.call(
                  Theme.of(context).brightness == Brightness.dark
                      ? ThemeMode.light
                      : ThemeMode.dark,
                );
                Navigator.pop(context);
              },
            ),
            SwitchListTile(
              title: Text(S.of(context).showFahrenheit),
              value: _showFahrenheit,
              onChanged: _toggleTemperatureUnit,
            ),
            SwitchListTile(
              title: Text(S.of(context).enableNotifications),
              value: _notificationsEnabled,
              onChanged: (v) => setState(() {
                _notificationsEnabled = v;
                _saveSettings();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAndFavorites() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Избранные города
        if (_favoriteCities.isNotEmpty)
          Expanded(
            child: ExpansionTile(
              title: Text(
                S.of(context).favorites,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveSize(18),
                ),
              ),
              children: _favoriteCities.map((city) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: responsiveSize(4),
                    horizontal: responsiveSize(8),
                  ),
                  child: ActionChip(
                    label: Text(city),
                    onPressed: () => _onCitySubmitted(city),
                  ),
                );
              }).toList(),
              backgroundColor: Colors.white.withOpacity(0.1),
              collapsedBackgroundColor: Colors.white.withOpacity(0.05),
              tilePadding: EdgeInsets.symmetric(horizontal: responsiveSize(8)),
            ),
          ),

        SizedBox(width: responsiveSize(16)),

        // Последние города
        if (_recentCities.isNotEmpty)
          Expanded(
            child: ExpansionTile(
              title: Text(
                S.of(context).recentCities,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: responsiveSize(18),
                ),
              ),
              children: _recentCities.take(10).map((city) {
                return Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: responsiveSize(4),
                    horizontal: responsiveSize(8),
                  ),
                  child: ActionChip(
                    label: Text(city),
                    onPressed: () => _onCitySubmitted(city),
                  ),
                );
              }).toList(),
              backgroundColor: Colors.white.withOpacity(0.1),
              collapsedBackgroundColor: Colors.white.withOpacity(0.05),
              tilePadding: EdgeInsets.symmetric(horizontal: responsiveSize(8)),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _getBackgroundGradientFromCode(_weatherCode);

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(gradient: gradient),
            width: double.infinity,
            height: double.infinity,
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsiveSize(16),
                    vertical: responsiveSize(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                      ),
                      Text(
                        S.of(context).appTitle,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsiveSize(20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsiveSize(16),
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _onCitySubmitted,
                    decoration: InputDecoration(
                      hintText: S.of(context).enterCity,
                      fillColor: Colors.white.withOpacity(0.2),
                      filled: true,
                      prefixIcon: const Icon(Icons.search, color: Colors.white),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsiveSize(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: responsiveSize(16)),
                        _buildWeatherCard(),
                        SizedBox(height: responsiveSize(16)),
                        if (_isLoading)
                          const CircularProgressIndicator(color: Colors.white)
                        else if (_error != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: responsiveSize(16),
                              vertical: responsiveSize(12),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: responsiveSize(16),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        SizedBox(height: responsiveSize(24)),
                        _buildRecentAndFavorites(),
                        SizedBox(height: responsiveSize(24)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
