import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/catch_item.dart';

/// Абстрактний репозиторій улову (підколекція `trips/{tripId}/catches`).
abstract class CatchRepository {
  Stream<List<CatchItem>> watchCatches(String tripId);
  Future<List<CatchItem>> getCatches(String tripId);
  Future<void> addCatch(String tripId, CatchItem catchItem);
  Future<void> updateCatch(String tripId, CatchItem catchItem);
  Future<void> deleteCatch(String tripId, String catchId);
}

/// Firestore-реалізація [CatchRepository].
class FirestoreCatchRepository implements CatchRepository {
  final FirebaseFirestore _db;

  FirestoreCatchRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _catches(String tripId) =>
      _db.collection('trips').doc(tripId).collection('catches');

  CatchItem _catchFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      CatchItem.fromJson(doc.data()!);

  @override
  Stream<List<CatchItem>> watchCatches(String tripId) => _catches(tripId)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => _catchFromDoc(doc)).toList());

  @override
  Future<List<CatchItem>> getCatches(String tripId) async {
    final snapshot = await _catches(tripId).get();
    return snapshot.docs.map((doc) => _catchFromDoc(doc)).toList();
  }

  @override
  Future<void> addCatch(String tripId, CatchItem catchItem) async {
    await _catches(tripId).doc(catchItem.id).set(catchItem.toJson());
  }

  @override
  Future<void> updateCatch(String tripId, CatchItem catchItem) async {
    await _catches(tripId).doc(catchItem.id).update(catchItem.toJson());
  }

  @override
  Future<void> deleteCatch(String tripId, String catchId) async {
    await _catches(tripId).doc(catchId).delete();
  }
}
