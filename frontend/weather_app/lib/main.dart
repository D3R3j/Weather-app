import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';
import 'generated/l10n.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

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
      locale: _locale,
      supportedLocales: S.delegate.supportedLocales,
      localizationsDelegates: const [
        S.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: WeatherScreen(onLocaleChange: setLocale),
      debugShowCheckedModeBanner: false,
    );
  }
}

class WeatherScreen extends StatefulWidget {
  final Function(Locale)? onLocaleChange;
  const WeatherScreen({super.key, this.onLocaleChange});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _cityController = TextEditingController();

  String _currentCity = '';
  double? _temp;
  int? _humidity;
  String? _description;
  bool _isLoading = false;
  String? _error;

  bool _showMoreDetails = false;
  Map<String, dynamic> _extraWeather = {};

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
    if (code == null) {
      return const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF0B3A66)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }

    if (code == 0 || code == 1) {
      // clear sky
      return const LinearGradient(
        colors: [Color(0xFFFFCF67), Color(0xFFFF6B6B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (code == 2 || code == 3) {
      // cloud
      return const LinearGradient(
        colors: [Color(0xFFB0BEC5), Color(0xFF455A64)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if ((code >= 51 && code <= 57) ||
        (code >= 61 && code <= 67) ||
        (code >= 80 && code <= 82)) {
      // rain / showers
      return const LinearGradient(
        colors: [Color(0xFF90CAF9), Color(0xFF1976D2)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if ((code >= 71 && code <= 77) || (code >= 85 && code <= 86)) {
      // snow
      return const LinearGradient(
        colors: [Color(0xFFE3F2FD), Color(0xFF90CAF9)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (code >= 95) {
      // thunderstorm
      return const LinearGradient(
        colors: [Color(0xFF4A148C), Color(0xFF880E4F)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (code == 45 || code == 48) {
      // fog
      return const LinearGradient(
        colors: [Color(0xFF78909C), Color(0xFF455A64)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else {
      // default
      return const LinearGradient(
        colors: [Color(0xFF0F172A), Color(0xFF0B3A66)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
  }

  String _localizedWeatherFromCode(int? code) {
    if (code == null) return '';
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

  IconData _iconForWeatherCode(int? code) {
    if (code == null) return Icons.wb_sunny;
    if (code == 0 || code == 1) return Icons.wb_sunny;
    if (code == 2 || code == 3) return Icons.cloud;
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
    if (code == 0 || code == 1) return Colors.yellow.shade600;
    if (code == 2 || code == 3) return Colors.grey.shade700;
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

  Future<void> _onCitySubmitted(String city) async {
    if (city.trim().isEmpty) return;
    final formattedCity = city.trim();
    setState(() {
      _currentCity = formattedCity;
      _error = null;
    });
    await _fetchWeatherForCity(formattedCity);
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
        final extra = data['extra'] ?? {};

        if (temp is num && humidity is num && description is String) {
          _animController.forward(from: 0.0);
          setState(() {
            _temp = temp.toDouble();
            _humidity = humidity.toInt();
            _description = description;

            // Сохраняем данные для кнопки "ещё"
            _extraWeather = {
              'wind_speed': extra['wind_speed'],
              'pressure': extra['pressure'],
              'clouds': extra['clouds'],
            };

            _error = null;
            _showMoreDetails = false;
          });
        } else {
          setState(() => _error = S.of(context).invalidFormat);
        }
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

  void _showCitySearchModal() {
    _cityController.text = '';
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
              S.of(context).searchCity,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityController,
              textInputAction: TextInputAction.search,
              onSubmitted: _onCitySubmitted,
              decoration: InputDecoration(
                hintText: S.of(context).enterCity,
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
                    child: Text(S.of(context).cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _onCitySubmitted(_cityController.text),
                    child: Text(S.of(context).confirm),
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
            tooltip: S.of(context).settings,
          ),
          const SizedBox(width: 4),
          IconButton(
            onPressed: _showCitySearchModal,
            icon: const Icon(Icons.search),
            color: Colors.white,
            tooltip: S.of(context).searchCity,
          ),
        ],
      ),
    );
  }

  Widget _buildExtraWeather() {
    final List<Widget> details = [];

    if (_extraWeather['wind_speed'] != null)
      details.add(
        Text('${S.of(context).windSpeed}: ${_extraWeather['wind_speed']} m/s'),
      );
    if (_extraWeather['pressure'] != null)
      details.add(
        Text('${S.of(context).pressure}: ${_extraWeather['pressure']} hPa'),
      );
    if (_extraWeather['clouds'] != null)
      details.add(
        Text('${S.of(context).cloudiness}: ${_extraWeather['clouds']}%'),
      );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: details
          .map(
            (widget) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: widget,
            ),
          )
          .toList(),
    );
  }

  Widget _buildWeatherCard() {
    int? code;
    if (_description != null) {
      code = int.tryParse(_description!);
    }
    final localizedDescription = _localizedWeatherFromCode(code);
    final icon = _iconForWeatherCode(code);
    final iconColor = _iconColorFromCode(code);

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
                            child: Icon(icon, size: 68, color: iconColor),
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
                                child: Text(localizedDescription),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${S.of(context).humidity}: ${_humidity ?? '--'}%',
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
                            tooltip: S.of(context).refresh,
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _showMoreDetails = !_showMoreDetails;
                              });
                            },
                            icon: Icon(
                              _showMoreDetails
                                  ? Icons.expand_less
                                  : Icons.more_horiz,
                            ),
                            tooltip: _showMoreDetails
                                ? S.of(context).less
                                : S.of(context).more,
                          ),
                        ],
                      ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                        child: Visibility(
                          visible: _showMoreDetails && _extraWeather.isNotEmpty,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: _buildExtraWeather(),
                          ),
                        ),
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
    final code = int.tryParse(_description ?? '');
    final gradient = _getBackgroundGradientFromCode(code);

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(S.of(context).settings),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(S.of(context).about),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(S.of(context).language),
                trailing: DropdownButton<Locale>(
                  value: Localizations.localeOf(context),
                  items: [
                    DropdownMenuItem(
                      value: const Locale('en'),
                      child: Text(S.of(context).english),
                    ),
                    DropdownMenuItem(
                      value: const Locale('ru'),
                      child: Text(S.of(context).russian),
                    ),
                  ],
                  onChanged: (locale) {
                    if (locale != null && widget.onLocaleChange != null)
                      widget.onLocaleChange!(locale);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Динамический градиент в зависимости от погоды
          AnimatedContainer(
            duration: const Duration(milliseconds: 800),
            decoration: BoxDecoration(gradient: gradient),
            width: double.infinity,
            height: double.infinity,
          ),
          // Контент поверх градиента
          SafeArea(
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
                                  S.of(context).weatherIn,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 500),
                                  child: Text(
                                    _currentCity.trim().isEmpty
                                        ? S.of(context).enterCity
                                        : cityInPrepositional(_currentCity),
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
                              child: Text(S.of(context).searchCityWeather),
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
        ],
      ),
    );
  }
}
