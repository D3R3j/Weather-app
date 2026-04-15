// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Weather App`
  String get appTitle {
    return Intl.message('Weather App', name: 'appTitle', desc: '', args: []);
  }

  /// `Enter city name`
  String get enterCity {
    return Intl.message(
      'Enter city name',
      name: 'enterCity',
      desc: '',
      args: [],
    );
  }

  /// `Your City`
  String get yourCity {
    return Intl.message('Your City', name: 'yourCity', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Weather in`
  String get weatherIn {
    return Intl.message('Weather in', name: 'weatherIn', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Less`
  String get less {
    return Intl.message('Less', name: 'less', desc: '', args: []);
  }

  /// `Wind speed`
  String get windSpeed {
    return Intl.message('Wind speed', name: 'windSpeed', desc: '', args: []);
  }

  /// `Pressure`
  String get pressure {
    return Intl.message('Pressure', name: 'pressure', desc: '', args: []);
  }

  /// `Cloudiness`
  String get cloudiness {
    return Intl.message('Cloudiness', name: 'cloudiness', desc: '', args: []);
  }

  /// `Humidity`
  String get humidity {
    return Intl.message('Humidity', name: 'humidity', desc: '', args: []);
  }

  /// `Clear Sky`
  String get clearSky {
    return Intl.message('Clear Sky', name: 'clearSky', desc: '', args: []);
  }

  /// `Mainly Clear`
  String get mainlyClear {
    return Intl.message(
      'Mainly Clear',
      name: 'mainlyClear',
      desc: '',
      args: [],
    );
  }

  /// `Partly Cloudy`
  String get partlyCloudy {
    return Intl.message(
      'Partly Cloudy',
      name: 'partlyCloudy',
      desc: '',
      args: [],
    );
  }

  /// `Overcast`
  String get overcast {
    return Intl.message('Overcast', name: 'overcast', desc: '', args: []);
  }

  /// `Fog`
  String get fog {
    return Intl.message('Fog', name: 'fog', desc: '', args: []);
  }

  /// `Rime Fog`
  String get rimeFog {
    return Intl.message('Rime Fog', name: 'rimeFog', desc: '', args: []);
  }

  /// `Light Drizzle`
  String get drizzleLight {
    return Intl.message(
      'Light Drizzle',
      name: 'drizzleLight',
      desc: '',
      args: [],
    );
  }

  /// `Moderate Drizzle`
  String get drizzleModerate {
    return Intl.message(
      'Moderate Drizzle',
      name: 'drizzleModerate',
      desc: '',
      args: [],
    );
  }

  /// `Dense Drizzle`
  String get drizzleDense {
    return Intl.message(
      'Dense Drizzle',
      name: 'drizzleDense',
      desc: '',
      args: [],
    );
  }

  /// `Light Freezing Drizzle`
  String get freezingDrizzleLight {
    return Intl.message(
      'Light Freezing Drizzle',
      name: 'freezingDrizzleLight',
      desc: '',
      args: [],
    );
  }

  /// `Dense Freezing Drizzle`
  String get freezingDrizzleDense {
    return Intl.message(
      'Dense Freezing Drizzle',
      name: 'freezingDrizzleDense',
      desc: '',
      args: [],
    );
  }

  /// `Light Rain`
  String get rainSlight {
    return Intl.message('Light Rain', name: 'rainSlight', desc: '', args: []);
  }

  /// `Moderate Rain`
  String get rainModerate {
    return Intl.message(
      'Moderate Rain',
      name: 'rainModerate',
      desc: '',
      args: [],
    );
  }

  /// `Heavy Rain`
  String get rainHeavy {
    return Intl.message('Heavy Rain', name: 'rainHeavy', desc: '', args: []);
  }

  /// `Light Freezing Rain`
  String get freezingRainLight {
    return Intl.message(
      'Light Freezing Rain',
      name: 'freezingRainLight',
      desc: '',
      args: [],
    );
  }

  /// `Heavy Freezing Rain`
  String get freezingRainHeavy {
    return Intl.message(
      'Heavy Freezing Rain',
      name: 'freezingRainHeavy',
      desc: '',
      args: [],
    );
  }

  /// `Light Snow`
  String get snowSlight {
    return Intl.message('Light Snow', name: 'snowSlight', desc: '', args: []);
  }

  /// `Moderate Snow`
  String get snowModerate {
    return Intl.message(
      'Moderate Snow',
      name: 'snowModerate',
      desc: '',
      args: [],
    );
  }

  /// `Heavy Snow`
  String get snowHeavy {
    return Intl.message('Heavy Snow', name: 'snowHeavy', desc: '', args: []);
  }

  /// `Snow Grains`
  String get snowGrains {
    return Intl.message('Snow Grains', name: 'snowGrains', desc: '', args: []);
  }

  /// `Light Rain Shower`
  String get rainShowerSlight {
    return Intl.message(
      'Light Rain Shower',
      name: 'rainShowerSlight',
      desc: '',
      args: [],
    );
  }

  /// `Moderate Rain Shower`
  String get rainShowerModerate {
    return Intl.message(
      'Moderate Rain Shower',
      name: 'rainShowerModerate',
      desc: '',
      args: [],
    );
  }

  /// `Heavy Rain Shower`
  String get rainShowerViolent {
    return Intl.message(
      'Heavy Rain Shower',
      name: 'rainShowerViolent',
      desc: '',
      args: [],
    );
  }

  /// `Light Snow Shower`
  String get snowShowerSlight {
    return Intl.message(
      'Light Snow Shower',
      name: 'snowShowerSlight',
      desc: '',
      args: [],
    );
  }

  /// `Heavy Snow Shower`
  String get snowShowerHeavy {
    return Intl.message(
      'Heavy Snow Shower',
      name: 'snowShowerHeavy',
      desc: '',
      args: [],
    );
  }

  /// `Thunderstorm`
  String get thunderstorm {
    return Intl.message(
      'Thunderstorm',
      name: 'thunderstorm',
      desc: '',
      args: [],
    );
  }

  /// `Thunderstorm with Light Hail`
  String get thunderstormHailLight {
    return Intl.message(
      'Thunderstorm with Light Hail',
      name: 'thunderstormHailLight',
      desc: '',
      args: [],
    );
  }

  /// `Thunderstorm with Heavy Hail`
  String get thunderstormHailHeavy {
    return Intl.message(
      'Thunderstorm with Heavy Hail',
      name: 'thunderstormHailHeavy',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `Invalid data format`
  String get invalidFormat {
    return Intl.message(
      'Invalid data format',
      name: 'invalidFormat',
      desc: '',
      args: [],
    );
  }

  /// `Network error`
  String get networkError {
    return Intl.message(
      'Network error',
      name: 'networkError',
      desc: '',
      args: [],
    );
  }

  /// `Server error`
  String get serverError {
    return Intl.message(
      'Server error',
      name: 'serverError',
      desc: '',
      args: [],
    );
  }

  /// `Search City Weather`
  String get searchCityWeather {
    return Intl.message(
      'Search City Weather',
      name: 'searchCityWeather',
      desc: '',
      args: [],
    );
  }

  /// `Change Language`
  String get changeLanguage {
    return Intl.message(
      'Change Language',
      name: 'changeLanguage',
      desc: '',
      args: [],
    );
  }

  /// `Toggle Theme`
  String get toggleTheme {
    return Intl.message(
      'Toggle Theme',
      name: 'toggleTheme',
      desc: '',
      args: [],
    );
  }

  /// `Favorites`
  String get favorites {
    return Intl.message('Favorites', name: 'favorites', desc: '', args: []);
  }

  /// `Add to Favorites`
  String get addToFavorites {
    return Intl.message(
      'Add to Favorites',
      name: 'addToFavorites',
      desc: '',
      args: [],
    );
  }

  /// `No favorite cities`
  String get noFavorites {
    return Intl.message(
      'No favorite cities',
      name: 'noFavorites',
      desc: '',
      args: [],
    );
  }

  /// `Show Fahrenheit`
  String get showFahrenheit {
    return Intl.message(
      'Show Fahrenheit',
      name: 'showFahrenheit',
      desc: '',
      args: [],
    );
  }

  /// `Enable Notifications`
  String get enableNotifications {
    return Intl.message(
      'Enable Notifications',
      name: 'enableNotifications',
      desc: '',
      args: [],
    );
  }

  /// `Mon`
  String get weekdayMon {
    return Intl.message('Mon', name: 'weekdayMon', desc: '', args: []);
  }

  /// `Tue`
  String get weekdayTue {
    return Intl.message('Tue', name: 'weekdayTue', desc: '', args: []);
  }

  /// `Wed`
  String get weekdayWed {
    return Intl.message('Wed', name: 'weekdayWed', desc: '', args: []);
  }

  /// `Thu`
  String get weekdayThu {
    return Intl.message('Thu', name: 'weekdayThu', desc: '', args: []);
  }

  /// `Fri`
  String get weekdayFri {
    return Intl.message('Fri', name: 'weekdayFri', desc: '', args: []);
  }

  /// `Sat`
  String get weekdaySat {
    return Intl.message('Sat', name: 'weekdaySat', desc: '', args: []);
  }

  /// `Sun`
  String get weekdaySun {
    return Intl.message('Sun', name: 'weekdaySun', desc: '', args: []);
  }

  /// `Remove from Favorites`
  String get removeFromFavorites {
    return Intl.message(
      'Remove from Favorites',
      name: 'removeFromFavorites',
      desc: '',
      args: [],
    );
  }

  /// `Recent cities`
  String get recentCities {
    return Intl.message(
      'Recent cities',
      name: 'recentCities',
      desc: '',
      args: [],
    );
  }

  /// `m/s`
  String get metersPerSecond {
    return Intl.message('m/s', name: 'metersPerSecond', desc: '', args: []);
  }

  /// `hPa`
  String get hectopascals {
    return Intl.message('hPa', name: 'hectopascals', desc: '', args: []);
  }

  /// `5-Day Forecast`
  String get forecastTitle {
    return Intl.message(
      '5-Day Forecast',
      name: 'forecastTitle',
      desc: '',
      args: [],
    );
  }

  /// `Full Weather Details`
  String get fullDetails {
    return Intl.message(
      'Full Weather Details',
      name: 'fullDetails',
      desc: '',
      args: [],
    );
  }

  /// `Wind Gust`
  String get windGust {
    return Intl.message('Wind Gust', name: 'windGust', desc: '', args: []);
  }

  /// `Feels Like`
  String get feelsLike {
    return Intl.message('Feels Like', name: 'feelsLike', desc: '', args: []);
  }

  /// `Visibility`
  String get visibility {
    return Intl.message('Visibility', name: 'visibility', desc: '', args: []);
  }

  /// `Precipitation`
  String get precipitation {
    return Intl.message(
      'Precipitation',
      name: 'precipitation',
      desc: '',
      args: [],
    );
  }

  /// `Period`
  String get period {
    return Intl.message('Period', name: 'period', desc: '', args: []);
  }

  /// `Day`
  String get dayTime {
    return Intl.message('Day', name: 'dayTime', desc: '', args: []);
  }

  /// `Night`
  String get nightTime {
    return Intl.message('Night', name: 'nightTime', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ru'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
