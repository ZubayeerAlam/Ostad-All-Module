import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_plan.dart';

class PreferencesService {
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keyRecentDestinations = 'recent_destinations';
  static const String _keyCachedTrips = 'cached_trips';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // Dark Mode
  bool isDarkMode() {
    return _prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<bool> setDarkMode(bool value) async {
    return await _prefs.setBool(_keyDarkMode, value);
  }

  // Recent Destinations
  List<String> getRecentDestinations() {
    return _prefs.getStringList(_keyRecentDestinations) ?? [];
  }

  Future<void> addRecentDestination(String destination) async {
    final current = getRecentDestinations();
    final updated = [destination, ...current.where((d) => d.toLowerCase() != destination.toLowerCase())];
    if (updated.length > 10) {
      updated.removeRange(10, updated.length);
    }
    await _prefs.setStringList(_keyRecentDestinations, updated);
  }

  // Cached Trips for offline access
  List<TripPlan> getCachedTrips() {
    final jsonString = _prefs.getString(_keyCachedTrips);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonString);
      return list.map((item) => TripPlan.fromMap(Map<String, dynamic>.from(item), item['id'] ?? '')).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCachedTrips(List<TripPlan> trips) async {
    final listMap = trips.map((t) {
      final map = t.toMap();
      map['id'] = t.id;
      return map;
    }).toList();
    await _prefs.setString(_keyCachedTrips, jsonEncode(listMap));
  }
}
