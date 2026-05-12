import 'package:ai_travelguide/models/trip_models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class FirebaseService {
  final _db = FirebaseFirestore.instance;

  // ── Save a trip ──────────────────────────────────────
  Future<String> saveTrip(TripModel trip) async {
    final ref = await _db
        .collection('users')
        .doc(trip.userId)
        .collection('trips')
        .add(trip.toMap());
    return ref.id;
  }

  // ── Get all trips for a user ─────────────────────────
  Stream<List<TripModel>> getTrips(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('trips')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => TripModel.fromMap(doc.data(), doc.id))
        .toList());
  }

  // ── Delete a trip ────────────────────────────────────
  Future<void> deleteTrip(String userId, String tripId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('trips')
        .doc(tripId)
        .delete();
  }

  // ── Update itinerary after AI generates ──────────────
  Future<void> updateTripItinerary({
    required String userId,
    required String tripId,
    required String itinerary,
    required String packingList,
    required String safetyTips,
    required double estimatedCost,
  }) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('trips')
        .doc(tripId)
        .update({
      'itinerary': itinerary,
      'packingList': packingList,
      'safetyTips': safetyTips,
      'estimatedCost': estimatedCost,
    });
  }
}
