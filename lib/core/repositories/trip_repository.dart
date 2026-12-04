import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip.dart';

/// Абстрактний репозиторій виїздів.
abstract class TripRepository {
  Stream<List<Trip>> watchTrips(String userId);
  Future<List<Trip>> getTrips(String userId);
  Future<Trip?> getTrip(String tripId);
  Future<void> addTrip(Trip trip);
  Future<void> updateTrip(Trip trip);
  Future<void> deleteTrip(String tripId);
}

/// Firestore-реалізація [TripRepository].
/// Кожен виїзд належить влаговікові з полем `userId` (опція А — персональний журнал).
class FirestoreTripRepository implements TripRepository {
  final FirebaseFirestore _db;

  FirestoreTripRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _trips =>
      _db.collection('trips');

  /// Підколекція улову `trips/{tripId}/catches`.
  CollectionReference<Map<String, dynamic>> _catches(String tripId) =>
      _db.collection('trips').doc(tripId).collection('catches');

  Trip _tripFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Trip.fromJson(doc.data()!);

  @override
  Stream<List<Trip>> watchTrips(String userId) => _trips
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => _tripFromDoc(doc)).toList());

  @override
  Future<List<Trip>> getTrips(String userId) async {
    final snapshot = await _trips.where('userId', isEqualTo: userId).get();
    return snapshot.docs.map((doc) => _tripFromDoc(doc)).toList();
  }

  @override
  Future<Trip?> getTrip(String tripId) async {
    final doc = await _trips.doc(tripId).get();
    if (!doc.exists) return null;
    return _tripFromDoc(doc);
  }

  @override
  Future<void> addTrip(Trip trip) async {
    await _trips.doc(trip.id).set(trip.toJson());
  }

  @override
  Future<void> updateTrip(Trip trip) async {
    await _trips.doc(trip.id).update(trip.toJson());
  }

  @override
  Future<void> deleteTrip(String tripId) async {
    // Спочатку видаляємо всі позиції улову з підколекції trips/{tripId}/catches,
    // а потім саме документо виїзду.
    final batch = _db.batch();
    final catchesSnap = await _catches(tripId).get();
    for (final doc in catchesSnap.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_trips.doc(tripId));
    await batch.commit();
  }
}
