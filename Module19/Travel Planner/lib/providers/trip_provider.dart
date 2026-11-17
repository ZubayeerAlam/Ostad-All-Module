import 'package:flutter/material.dart';
import '../models/trip_plan.dart';
import '../services/ai_service.dart';
import '../services/firestore_service.dart';
import '../services/preferences_service.dart';

class TripProvider extends ChangeNotifier {
  final AiService _aiService;
  final FirestoreService _firestoreService;
  final PreferencesService _prefsService;

  List<TripPlan> _savedTrips = [];
  TripPlan? _currentGeneratedTrip;
  bool _isGenerating = false;
  bool _isLoadingTrips = false;
  String? _error;

  TripProvider(
    this._aiService,
    this._firestoreService,
    this._prefsService,
  ) {
    _loadCachedTrips();
  }

  List<TripPlan> get savedTrips => _savedTrips;
  TripPlan? get currentGeneratedTrip => _currentGeneratedTrip;
  bool get isGenerating => _isGenerating;
  bool get isLoadingTrips => _isLoadingTrips;
  String? get error => _error;
  List<String> get recentSearches => _prefsService.getRecentDestinations();

  void _loadCachedTrips() {
    _savedTrips = _prefsService.getCachedTrips();
    notifyListeners();
  }

  Future<void> fetchUserTrips(String userId) async {
    if (userId.isEmpty) return;
    _isLoadingTrips = true;
    notifyListeners();

    try {
      final trips = await _firestoreService.getUserTrips(userId);
      _savedTrips = trips;
      await _prefsService.saveCachedTrips(_savedTrips);
    } catch (_) {
      // Fallback to locally cached trips if Firestore offline
      _savedTrips = _prefsService.getCachedTrips();
    } finally {
      _isLoadingTrips = false;
      notifyListeners();
    }
  }

  Future<TripPlan?> generateTrip({
    required String userId,
    required String destination,
    required int durationDays,
    required String budgetCategory,
    required String travelStyle,
    List<String> interests = const [],
  }) async {
    _isGenerating = true;
    _error = null;
    notifyListeners();

    try {
      await _prefsService.addRecentDestination(destination);

      final trip = await _aiService.generateTravelPlan(
        userId: userId,
        destination: destination,
        durationDays: durationDays,
        budgetCategory: budgetCategory,
        travelStyle: travelStyle,
        interests: interests,
      );

      _currentGeneratedTrip = trip;
      _isGenerating = false;
      notifyListeners();
      return trip;
    } catch (e) {
      _error = 'Failed to generate itinerary: ${e.toString()}';
      _isGenerating = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> saveTrip(TripPlan trip) async {
    try {
      // Add locally first
      final index = _savedTrips.indexWhere((t) => t.id == trip.id);
      if (index >= 0) {
        _savedTrips[index] = trip;
      } else {
        _savedTrips.insert(0, trip);
      }
      await _prefsService.saveCachedTrips(_savedTrips);
      notifyListeners();

      // Sync to Firestore
      await _firestoreService.saveTripPlan(trip);
      return true;
    } catch (_) {
      // Local save already succeeded
      return true;
    }
  }

  Future<bool> deleteTrip(String tripId) async {
    try {
      _savedTrips.removeWhere((t) => t.id == tripId);
      await _prefsService.saveCachedTrips(_savedTrips);
      notifyListeners();

      await _firestoreService.deleteTripPlan(tripId);
      return true;
    } catch (_) {
      return true;
    }
  }

  void setCurrentTrip(TripPlan trip) {
    _currentGeneratedTrip = trip;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
