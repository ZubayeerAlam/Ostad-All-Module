import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip_plan.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collectionTrips = 'trips';

  // Save or update a trip plan
  Future<void> saveTripPlan(TripPlan trip) async {
    final docRef = _db.collection(_collectionTrips).doc(trip.id);
    await docRef.set(trip.toMap(), SetOptions(merge: true));
  }

  // Get user trip plans stream
  Stream<List<TripPlan>> getUserTripsStream(String userId) {
    return _db
        .collection(_collectionTrips)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final trips = snapshot.docs.map((doc) {
        return TripPlan.fromMap(doc.data(), doc.id);
      }).toList();

      // Sort locally by creation date descending
      trips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return trips;
    });
  }

  // Get user trip plans once
  Future<List<TripPlan>> getUserTrips(String userId) async {
    final query = await _db
        .collection(_collectionTrips)
        .where('userId', isEqualTo: userId)
        .get();

    final trips = query.docs.map((doc) {
      return TripPlan.fromMap(doc.data(), doc.id);
    }).toList();

    trips.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return trips;
  }

  // Delete a trip plan
  Future<void> deleteTripPlan(String tripId) async {
    await _db.collection(_collectionTrips).doc(tripId).delete();
  }
}
