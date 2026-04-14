import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// URL бэкенда — измените при необходимости (напр. для мобильного устройства)
const String _backendUrl = 'http://127.0.0.1:8081';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5C9BF0),
          brightness: Brightness.light,
        ),
        fontFamily: '.SF Pro Display',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5C9BF0),
          brightness: Brightness.dark,
        ),
        fontFamily: '.SF Pro Display',
      ),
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
  final FocusNode _searchFocus = FocusNode();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _currentCity = '';
  double? _temp;
  double? _tempCelsius;
  int? _weatherCode;
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _extraWeather = {};
  List<Map<String, dynamic>> _forecast = [];
  List<String> _favoriteCities = [];
  List<String> _recentCities = [];
  bool _showFahrenheit = false;
  bool _notificationsEnabled = false;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    );
    _loadFavorites();
    _loadSettings();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _searchFocus.dispose();
    _animController.dispose();
    super.dispose();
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

  // ─── Weather color theming ────────────────────────────────────

  Color _primaryColorFromCode(int? code) {
    if (code == null) return const Color(0xFF4A90D9);
    if (code <= 1) return const Color(0xFFF5A623);
    if (code <= 3) return const Color(0xFF7F8C8D);
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82)) return const Color(0xFF3498DB);
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86))
      return const Color(0xFFAED6F1);
    if (code >= 95) return const Color(0xFF6C3483);
    if (code == 45 || code == 48) return const Color(0xFF85929E);
    return const Color(0xFF4A90D9);
  }

  Color _secondaryColorFromCode(int? code) {
    if (code == null) return const Color(0xFF2E86C1);
    if (code <= 1) return const Color(0xFFE74C3C);
    if (code <= 3) return const Color(0xFF2C3E50);
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82)) return const Color(0xFF1A5276);
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86))
      return const Color(0xFF5DADE2);
    if (code >= 95) return const Color(0xFF4A235A);
    if (code == 45 || code == 48) return const Color(0xFF2C3E50);
    return const Color(0xFF2E86C1);
  }

  Gradient _getBackgroundGradientFromCode(int? code) {
    final primary = _primaryColorFromCode(code);
    final secondary = _secondaryColorFromCode(code);
    return LinearGradient(
      colors: [primary, secondary],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.0, 1.0],
    );
  }

  // ─── Icons ────────────────────────────────────────────────────

  IconData _iconForWeatherCode(int? code) {
    if (code == null) return Icons.wb_sunny_outlined;
    if (code <= 1) return Icons.wb_sunny_outlined;
    if (code <= 3) return Icons.cloud_outlined;
    if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82)) return Icons.water_drop_outlined;
    if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86))
      return Icons.ac_unit_outlined;
    if (code >= 95) return Icons.thunderstorm_outlined;
    if (code == 45 || code == 48) return Icons.cloud_queue_outlined;
    return Icons.wb_sunny_outlined;
  }

  // ─── Localized descriptions ───────────────────────────────────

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

  // ─── Temperature conversion ───────────────────────────────────

  double _celsiusToFahrenheit(double c) => (c * 9 / 5) + 32;

  // ─── Fetch weather ────────────────────────────────────────────

  Future<void> _onCitySubmitted(String city) async {
    if (city.trim().isEmpty) return;
    _searchFocus.unfocus();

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
  }

  Future<void> _fetchWeatherForCity(String city) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse(
          '$_backendUrl/weather?city=${Uri.encodeComponent(city)}',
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
        });
        _animController.forward(from: 0);
      } else {
        setState(() => _error = S.of(context).serverError);
      }
    } catch (e) {
      setState(() => _error = S.of(context).networkError);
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

  void _toggleFavorite() {
    if (_currentCity.isEmpty) return;
    setState(() {
      if (_favoriteCities.contains(_currentCity)) {
        _favoriteCities.remove(_currentCity);
      } else {
        _favoriteCities.add(_currentCity);
      }
      _saveFavorites();
    });
  }

  void _resetState() {
    _cityController.clear();
    setState(() {
      _currentCity = '';
      _temp = null;
      _tempCelsius = null;
      _weatherCode = null;
      _error = null;
      _extraWeather = {};
      _forecast = [];
    });
    _animController.forward(from: 0);
  }

  // ─── UI Builders ──────────────────────────────────────────────

  List<String> get _suggestions {
    final query = _cityController.text.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final all = <String>{..._favoriteCities, ..._recentCities};
    return all
        .where((c) => c.toLowerCase().contains(query))
        .take(5)
        .toList();
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          TextField(
            controller: _cityController,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            onSubmitted: _onCitySubmitted,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: S.of(context).enterCity,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
              filled: true,
              fillColor: Colors.white.withOpacity(0.15),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: _cityController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white70),
                      onPressed: _resetState,
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.4)),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
          if (_suggestions.isNotEmpty && _searchFocus.hasFocus)
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Column(
                children: _suggestions.map((city) {
                  final isFav = _favoriteCities.contains(city);
                  return Material(
                    color: Colors.transparent,
                    child: ListTile(
                      leading: Icon(
                        isFav ? Icons.star : Icons.history,
                        color: isFav ? Colors.amber : Colors.white70,
                        size: 20,
                      ),
                      title: Text(
                        city,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      onTap: () {
                        _cityController.text = city;
                        _onCitySubmitted(city);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeather() {
    if (_temp == null) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // City name
                  if (_currentCity.isNotEmpty)
                    Text(
                      _currentCity,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  if (_currentCity.isNotEmpty) const SizedBox(height: 12),

                  // Weather icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconForWeatherCode(_weatherCode),
                      size: 64,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Temperature
                  Text(
                    '${_temp?.toStringAsFixed(1)}°',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w200,
                      letterSpacing: -2,
                    ),
                  ),

                  // Description
                  Text(
                    _localizedDescription(_weatherCode),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Extra info collapsible (compact)
                  _buildExtraInfoDropdown(),
                ],
              ),
            ),
            // Favorite button — top-right corner
            Positioned(
              top: 12,
              right: 12,
              child: _buildFavoriteButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExtraInfoDropdown() {
    final items = [
      _ExtraInfoItem(
        icon: Icons.air_outlined,
        label: S.of(context).windSpeed,
        value: '${_extraWeather['wind_speed']} ${S.of(context).metersPerSecond}',
      ),
      _ExtraInfoItem(
        icon: Icons.speed_outlined,
        label: S.of(context).pressure,
        value: '${_extraWeather['pressure']} ${S.of(context).hectopascals}',
      ),
      _ExtraInfoItem(
        icon: Icons.water_drop_outlined,
        label: S.of(context).humidity,
        value: '${_extraWeather['humidity']}%',
      ),
      _ExtraInfoItem(
        icon: Icons.cloud_outlined,
        label: S.of(context).cloudiness,
        value: '${_extraWeather['clouds']}%',
      ),
    ];

    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        splashColor: Colors.white.withOpacity(0.05),
        hoverColor: Colors.white.withOpacity(0.05),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.info_outline, color: Colors.white70, size: 20),
        title: Text(
          S.of(context).more,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        collapsedBackgroundColor: Colors.white.withOpacity(0.08),
        backgroundColor: Colors.white.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        iconColor: Colors.white,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: items.map((item) {
                return Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon,
                          color: Colors.white.withOpacity(0.7), size: 22),
                      const SizedBox(height: 4),
                      Text(
                        item.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullDetailsDropdown() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.white.withOpacity(0.05),
          hoverColor: Colors.white.withOpacity(0.05),
        ),
        child: ExpansionTile(
          leading: const Icon(Icons.list_alt, color: Colors.white70, size: 24),
          title: Text(
            S.of(context).fullDetails,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            '${_currentCity} — ${_localizedDescription(_weatherCode)}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
          collapsedBackgroundColor: Colors.transparent,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide.none,
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide.none,
          ),
          iconColor: Colors.white,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  // Row 1: Wind & Pressure
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDetailItem(
                        Icons.air_outlined,
                        S.of(context).windSpeed,
                        '${_extraWeather['wind_speed']} ${S.of(context).metersPerSecond}',
                      ),
                      _buildDetailItem(
                        Icons.speed_outlined,
                        S.of(context).pressure,
                        '${_extraWeather['pressure']} ${S.of(context).hectopascals}',
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  // Row 2: Humidity & Clouds
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDetailItem(
                        Icons.water_drop_outlined,
                        S.of(context).humidity,
                        '${_extraWeather['humidity']}%',
                      ),
                      _buildDetailItem(
                        Icons.cloud_outlined,
                        S.of(context).cloudiness,
                        '${_extraWeather['clouds']}%',
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 24),
                  // Row 3: Feels like & Weather code
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDetailItem(
                        Icons.thermostat_outlined,
                        'Feels like',
                        '${_tempCelsius?.toStringAsFixed(1)}°C / ${_celsiusToFahrenheit(_tempCelsius!).toStringAsFixed(1)}°F',
                      ),
                      _buildDetailItem(
                        Icons.info_outline,
                        'WMO Code',
                        '${_weatherCode ?? 0}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.7), size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteButton() {
    final isFav = _favoriteCities.contains(_currentCity);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _toggleFavorite,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isFav
                ? Colors.amber.withOpacity(0.25)
                : Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isFav
                  ? Colors.amber.withOpacity(0.4)
                  : Colors.white.withOpacity(0.12),
            ),
          ),
          child: Icon(
            isFav ? Icons.star : Icons.star_border,
            color: isFav ? Colors.amber : Colors.white70,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildForecastSection() {
    if (_forecast.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            S.of(context).forecastTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ),
        SizedBox(
          height: 150,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardCount = _forecast.length;
              final gap = 6.0;
              final padding = 16.0;
              final totalGaps = (cardCount - 1) * gap + padding * 2;
              final cardWidth =
                  (constraints.maxWidth - totalGaps) / cardCount;

              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _forecast.length,
                itemBuilder: (context, index) {
                  final f = _forecast[index];
                  final date =
                      DateTime.fromMillisecondsSinceEpoch(f['date'] * 1000);
                  final temp = (f['temp'] as num).toDouble();
                  final code = f['weather_code'] as int?;
                  final dayName = _getDayName(date);

                  return Container(
                    width: cardWidth,
                    margin: EdgeInsets.only(
                      right: index == cardCount - 1 ? 0 : gap / 2,
                      left: index == 0 ? 0 : gap / 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dayName,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Icon(
                          _iconForWeatherCode(code),
                          color: Colors.white,
                          size: 36,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${temp.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            _localizedDescription(code),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 10,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _getDayName(DateTime date) {
    final weekdays = [
      S.of(context).weekdaySun,
      S.of(context).weekdayMon,
      S.of(context).weekdayTue,
      S.of(context).weekdayWed,
      S.of(context).weekdayThu,
      S.of(context).weekdayFri,
      S.of(context).weekdaySat,
    ];
    return weekdays[date.weekday % 7];
  }

  Widget _buildErrorState() {
    if (_error == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Drawer ───────────────────────────────────────────────────

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _primaryColorFromCode(_weatherCode),
                    _secondaryColorFromCode(_weatherCode),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.cloud_outlined,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    S.of(context).appTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // Language
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(S.of(context).changeLanguage),
                    trailing: Text(
                      Localizations.localeOf(context).languageCode.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      final newLocale =
                          Localizations.localeOf(context).languageCode == 'en'
                              ? const Locale('ru')
                              : const Locale('en');
                      widget.onLocaleChange?.call(newLocale);
                      Navigator.pop(context);
                    },
                  ),

                  // Theme
                  ListTile(
                    leading: const Icon(Icons.brightness_6),
                    title: Text(S.of(context).toggleTheme),
                    trailing: Icon(
                      Theme.of(context).brightness == Brightness.dark
                          ? Icons.dark_mode
                          : Icons.light_mode,
                    ),
                    onTap: () {
                      widget.onThemeChange?.call(
                        Theme.of(context).brightness == Brightness.dark
                            ? ThemeMode.light
                            : ThemeMode.dark,
                      );
                      Navigator.pop(context);
                    },
                  ),

                  const Divider(height: 1),

                  // Fahrenheit toggle
                  SwitchListTile(
                    title: Text(S.of(context).showFahrenheit),
                    value: _showFahrenheit,
                    onChanged: _toggleTemperatureUnit,
                    secondary: const Icon(Icons.thermostat),
                  ),

                  // Notifications (TODO)
                  SwitchListTile(
                    title: Text(S.of(context).enableNotifications),
                    value: _notificationsEnabled,
                    onChanged: (v) => setState(() {
                      _notificationsEnabled = v;
                      _saveSettings();
                    }),
                    secondary: const Icon(Icons.notifications_none),
                  ),

                  const Divider(height: 1),

                  // Favorite cities
                  if (_favoriteCities.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        S.of(context).favorites,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ..._favoriteCities.map((city) {
                      return ListTile(
                        leading: const Icon(Icons.star, size: 20, color: Colors.amber),
                        title: Text(city, style: const TextStyle(fontSize: 14)),
                        dense: true,
                        onTap: () {
                          Navigator.pop(context);
                          _cityController.text = city;
                          _onCitySubmitted(city);
                        },
                      );
                    }),
                  ],

                  // Recent cities
                  if (_recentCities.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        S.of(context).recentCities,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ..._recentCities.take(8).map((city) {
                      return ListTile(
                        leading: const Icon(Icons.history, size: 20),
                        title: Text(city, style: const TextStyle(fontSize: 14)),
                        dense: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            setState(() {
                              _recentCities.remove(city);
                              _saveRecent();
                            });
                          },
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _cityController.text = city;
                          _onCitySubmitted(city);
                        },
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Main build ───────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final hasData = _temp != null;
    final screenHt = MediaQuery.of(context).size.height;

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      drawer: _buildDrawer(),
      body: AnimatedGradientBackground(
        gradient: _getBackgroundGradientFromCode(_weatherCode),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth > 600
                  ? 600.0
                  : constraints.maxWidth;

              return Stack(
                children: [
                  // Scrollable weather content
                  Positioned.fill(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: () async {
                              if (_currentCity.isNotEmpty) {
                                await _fetchWeatherForCity(_currentCity);
                              }
                            },
                            color: Colors.white,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.only(
                                top: hasData ? 140 : 0,
                                bottom: 32,
                              ),
                              child: Center(
                                child: SizedBox(
                                  width: maxWidth,
                                  child: Column(
                                    children: [
                                      if (hasData) _buildCurrentWeather(),
                                      if (hasData)
                                        const SizedBox(height: 8),
                                      if (hasData) _buildForecastSection(),
                                      if (hasData) _buildFullDetailsDropdown(),
                                      _buildErrorState(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),

                  // Floating header — slides from center to top
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    left: 0,
                    right: 0,
                    top: hasData ? 0 : (screenHt - 160) * 0.5,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      color: hasData ? _primaryColorFromCode(_weatherCode) : null,
                      child: Center(
                        child: SizedBox(
                          width: maxWidth,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      hasData
                                          ? MainAxisAlignment.spaceBetween
                                          : MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.menu,
                                        color: Colors.white,
                                      ),
                                      onPressed: () =>
                                          _scaffoldKey.currentState
                                              ?.openDrawer(),
                                    ),
                                    Text(
                                      S.of(context).appTitle,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: hasData ? 18 : 28,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(width: 48),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _buildSearchBar(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─── Animated gradient background widget ────────────────────────

class AnimatedGradientBackground extends StatefulWidget {
  final Gradient gradient;
  final Widget child;

  const AnimatedGradientBackground({
    super.key,
    required this.gradient,
    required this.child,
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState
    extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late Gradient _oldGradient;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _oldGradient = widget.gradient;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedGradientBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gradient != widget.gradient) {
      _oldGradient = oldWidget.gradient;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(gradient: _oldGradient),
        ),
        FadeTransition(
          opacity: _animation,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: widget.gradient),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// ─── Extra info item model ──────────────────────────────────────

class _ExtraInfoItem {
  final IconData icon;
  final String label;
  final String value;

  _ExtraInfoItem({required this.icon, required this.label, required this.value});
}
