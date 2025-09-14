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

  /// `Your City`
  String get yourCity {
    return Intl.message('Your City', name: 'yourCity', desc: '', args: []);
  }

  /// `Search City`
  String get searchCity {
    return Intl.message('Search City', name: 'searchCity', desc: '', args: []);
  }

  /// `Enter city`
  String get enterCity {
    return Intl.message('Enter city', name: 'enterCity', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Set current location`
  String get setLocation {
    return Intl.message(
      'Set current location',
      name: 'setLocation',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `English`
  String get english {
    return Intl.message('English', name: 'english', desc: '', args: []);
  }

  /// `Russian`
  String get russian {
    return Intl.message('Russian', name: 'russian', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Weather in`
  String get weatherIn {
    return Intl.message('Weather in', name: 'weatherIn', desc: '', args: []);
  }

  /// `Search city to get weather`
  String get searchCityWeather {
    return Intl.message(
      'Search city to get weather',
      name: 'searchCityWeather',
      desc: '',
      args: [],
    );
  }

  /// `Invalid response format`
  String get invalidFormat {
    return Intl.message(
      'Invalid response format',
      name: 'invalidFormat',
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

  /// `Network error`
  String get networkError {
    return Intl.message(
      'Network error',
      name: 'networkError',
      desc: '',
      args: [],
    );
  }

  /// `Weather`
  String get appTitle {
    return Intl.message('Weather', name: 'appTitle', desc: '', args: []);
  }

  /// `Humidity`
  String get humidity {
    return Intl.message('Humidity', name: 'humidity', desc: '', args: []);
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Feature coming soon`
  String get comingSoon {
    return Intl.message(
      'Feature coming soon',
      name: 'comingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Feature coming soon`
  String get featureComingSoon {
    return Intl.message(
      'Feature coming soon',
      name: 'featureComingSoon',
      desc: '',
      args: [],
    );
  }

  /// `Clear sky`
  String get clearSky {
    return Intl.message('Clear sky', name: 'clearSky', desc: '', args: []);
  }

  /// `Mainly clear`
  String get mainlyClear {
    return Intl.message(
      'Mainly clear',
      name: 'mainlyClear',
      desc: '',
      args: [],
    );
  }

  /// `Partly cloudy`
  String get partlyCloudy {
    return Intl.message(
      'Partly cloudy',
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

  /// `Depositing rime fog`
  String get rimeFog {
    return Intl.message(
      'Depositing rime fog',
      name: 'rimeFog',
      desc: '',
      args: [],
    );
  }

  /// `Light drizzle`
  String get drizzleLight {
    return Intl.message(
      'Light drizzle',
      name: 'drizzleLight',
      desc: '',
      args: [],
    );
  }

  /// `Moderate drizzle`
  String get drizzleModerate {
    return Intl.message(
      'Moderate drizzle',
      name: 'drizzleModerate',
      desc: '',
      args: [],
    );
  }

  /// `Dense drizzle`
  String get drizzleDense {
    return Intl.message(
      'Dense drizzle',
      name: 'drizzleDense',
      desc: '',
      args: [],
    );
  }

  /// `Light freezing drizzle`
  String get freezingDrizzleLight {
    return Intl.message(
      'Light freezing drizzle',
      name: 'freezingDrizzleLight',
      desc: '',
      args: [],
    );
  }

  /// `Dense freezing drizzle`
  String get freezingDrizzleDense {
    return Intl.message(
      'Dense freezing drizzle',
      name: 'freezingDrizzleDense',
      desc: '',
      args: [],
    );
  }

  /// `Slight rain`
  String get rainSlight {
    return Intl.message('Slight rain', name: 'rainSlight', desc: '', args: []);
  }

  /// `Moderate rain`
  String get rainModerate {
    return Intl.message(
      'Moderate rain',
      name: 'rainModerate',
      desc: '',
      args: [],
    );
  }

  /// `Heavy rain`
  String get rainHeavy {
    return Intl.message('Heavy rain', name: 'rainHeavy', desc: '', args: []);
  }

  /// `Light freezing rain`
  String get freezingRainLight {
    return Intl.message(
      'Light freezing rain',
      name: 'freezingRainLight',
      desc: '',
      args: [],
    );
  }

  /// `Heavy freezing rain`
  String get freezingRainHeavy {
    return Intl.message(
      'Heavy freezing rain',
      name: 'freezingRainHeavy',
      desc: '',
      args: [],
    );
  }

  /// `Slight snow`
  String get snowSlight {
    return Intl.message('Slight snow', name: 'snowSlight', desc: '', args: []);
  }

  /// `Moderate snow`
  String get snowModerate {
    return Intl.message(
      'Moderate snow',
      name: 'snowModerate',
      desc: '',
      args: [],
    );
  }

  /// `Heavy snow`
  String get snowHeavy {
    return Intl.message('Heavy snow', name: 'snowHeavy', desc: '', args: []);
  }

  /// `Snow grains`
  String get snowGrains {
    return Intl.message('Snow grains', name: 'snowGrains', desc: '', args: []);
  }

  /// `Slight rain shower`
  String get rainShowerSlight {
    return Intl.message(
      'Slight rain shower',
      name: 'rainShowerSlight',
      desc: '',
      args: [],
    );
  }

  /// `Moderate rain shower`
  String get rainShowerModerate {
    return Intl.message(
      'Moderate rain shower',
      name: 'rainShowerModerate',
      desc: '',
      args: [],
    );
  }

  /// `Violent rain shower`
  String get rainShowerViolent {
    return Intl.message(
      'Violent rain shower',
      name: 'rainShowerViolent',
      desc: '',
      args: [],
    );
  }

  /// `Slight snow shower`
  String get snowShowerSlight {
    return Intl.message(
      'Slight snow shower',
      name: 'snowShowerSlight',
      desc: '',
      args: [],
    );
  }

  /// `Heavy snow shower`
  String get snowShowerHeavy {
    return Intl.message(
      'Heavy snow shower',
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

  /// `Thunderstorm with slight hail`
  String get thunderstormHailLight {
    return Intl.message(
      'Thunderstorm with slight hail',
      name: 'thunderstormHailLight',
      desc: '',
      args: [],
    );
  }

  /// `Thunderstorm with heavy hail`
  String get thunderstormHailHeavy {
    return Intl.message(
      'Thunderstorm with heavy hail',
      name: 'thunderstormHailHeavy',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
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

  /// `Less`
  String get less {
    return Intl.message('Less', name: 'less', desc: '', args: []);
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
