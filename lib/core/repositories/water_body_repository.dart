import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/water_body.dart';

/// Абстрактний репозиторій водойм.
abstract class WaterBodyRepository {
  Stream<List<WaterBody>> watchWaterBodies(String userId);
  Future<List<WaterBody>> getWaterBodies(String userId);
  Future<WaterBody?> getWaterBody(String id);
  Future<void> addWaterBody(WaterBody body);
  Future<void> updateWaterBody(WaterBody body);
  Future<void> deleteWaterBody(String id);
  /// Збільшує лічильник виїздів для водойми з такою назвою.
  Future<void> incrementTripsCount(String name, String userId);
  /// Зменшує лічильник виїздів для водойми з такою назвою (не нижче за 0).
  Future<void> decrementTripsCount(String name, String userId);
}

/// Firestore-реалізація [WaterBodyRepository].
class FirestoreWaterBodyRepository implements WaterBodyRepository {
  final FirebaseFirestore _db;

  FirestoreWaterBodyRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bodies =>
      _db.collection('water_bodies');

  WaterBody _bodyFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      WaterBody.fromJson(doc.data()!);

  @override
  Stream<List<WaterBody>> watchWaterBodies(String userId) => _bodies
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => _bodyFromDoc(doc)).toList());

  @override
  Future<List<WaterBody>> getWaterBodies(String userId) async {
    final snapshot = await _bodies.where('userId', isEqualTo: userId).get();
    return snapshot.docs.map((doc) => _bodyFromDoc(doc)).toList();
  }

  @override
  Future<WaterBody?> getWaterBody(String id) async {
    final doc = await _bodies.doc(id).get();
    if (!doc.exists) return null;
    return _bodyFromDoc(doc);
  }

  @override
  Future<void> addWaterBody(WaterBody body) async {
    await _bodies.doc(body.id).set(body.toJson());
  }

  @override
  Future<void> updateWaterBody(WaterBody body) async {
    await _bodies.doc(body.id).update(body.toJson());
  }

  @override
  Future<void> deleteWaterBody(String id) async {
    await _bodies.doc(id).delete();
  }

  @override
  Future<void> incrementTripsCount(String name, String userId) async {
    // Фільтруємо і за userId, інакше правила безпеки Firestore (isOwner)
    // відхилять запит з permission-denied: запит може повернути чужі документи.
    final snap = await _bodies
        .where('name', isEqualTo: name)
        .where('userId', isEqualTo: userId)
        .get();
    final owned = snap.docs.where((d) => d.data()['userId'] == userId).toList();
    if (owned.isEmpty) {
      // Водойми з такою назвою ще немає — створюємо, щоб лічільник виїздів працював.
      final ref = await _bodies.add({
        'name': name,
        'userId': userId,
        'type': '',
        'location': '',
        'notes': '',
        'imageUrl': '',
        'tripsCount': 1,
      });
      // Зберігаємо id документа у полі id, інакше fromJson не зможе його прочитати
      // (json['id'] as String кине TypeCastError на null і увесь стрім списків зламається).
      await ref.update({'id': ref.id});
      return;
    }
    await _bodies.doc(owned.first.id).update({'tripsCount': FieldValue.increment(1)});
  }

  @override
  Future<void> decrementTripsCount(String name, String userId) async {
    final snap = await _bodies
        .where('name', isEqualTo: name)
        .where('userId', isEqualTo: userId)
        .get();
    final owned = snap.docs.where((d) => d.data()['userId'] == userId).toList();
    if (owned.isEmpty) return;
    await _bodies.doc(owned.first.id).update({'tripsCount': FieldValue.increment(-1)});
  }
}
