import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tackle.dart';

/// Абстрактний репозиторій снастей.
abstract class TackleRepository {
  Stream<List<Tackle>> watchTackle(String userId);
  Future<List<Tackle>> getTackle(String userId);
  Future<Tackle?> getTackleItem(String id);
  Future<void> addTackle(Tackle item);
  Future<void> updateTackle(Tackle item);
  Future<void> deleteTackle(String id);
  /// Збільшує лічильник виїздів для снасті з таким ім'ям.
  Future<void> incrementTripsCount(String name, String userId);
  /// Зменшує лічильник виїздів для снасті з таким ім'ям (не нижче за 0).
  Future<void> decrementTripsCount(String name, String userId);
}

/// Firestore-реалізація [TackleRepository].
class FirestoreTackleRepository implements TackleRepository {
  final FirebaseFirestore _db;

  FirestoreTackleRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tackle =>
      _db.collection('tackle');

  /// Перетворює документ Firestore у [Tackle].
  /// Повертає `null`, якщо документ не містить даних або його поля не
  /// зрівнянні з моделлю: один пошкоджений документ не повинен ламати
  /// увесь стрім списку снастей.
  Tackle? _tackleFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    try {
      return Tackle.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<Tackle>> watchTackle(String userId) => _tackle
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => _tackleFromDoc(doc))
          .whereType<Tackle>()
          .toList());

  @override
  Future<List<Tackle>> getTackle(String userId) async {
    final snapshot = await _tackle.where('userId', isEqualTo: userId).get();
    return snapshot.docs
        .map((doc) => _tackleFromDoc(doc))
        .whereType<Tackle>()
        .toList();
  }

  @override
  Future<Tackle?> getTackleItem(String id) async {
    final doc = await _tackle.doc(id).get();
    if (!doc.exists) return null;
    return _tackleFromDoc(doc);
  }

  @override
  Future<void> addTackle(Tackle item) async {
    await _tackle.doc(item.id).set(item.toJson());
  }

  @override
  Future<void> updateTackle(Tackle item) async {
    await _tackle.doc(item.id).update(item.toJson());
  }

  @override
  Future<void> deleteTackle(String id) async {
    await _tackle.doc(id).delete();
  }

  @override
  Future<void> incrementTripsCount(String name, String userId) async {
    // Фільтруємо і за userId, інакше правила безпеки Firestore (isOwner)
    // відхилять запит з permission-denied: запит може повернути чужі документи.
    final snap = await _tackle
        .where('name', isEqualTo: name)
        .where('userId', isEqualTo: userId)
        .get();
    final owned = snap.docs.where((d) => d.data()['userId'] == userId).toList();
    if (owned.isEmpty) {
      final ref = await _tackle.add({
        'name': name,
        'userId': userId,
        'category': '',
        'notes': '',
        'tripsCount': 1,
      });
      // Зберігаємо id документа у полі id, інакше fromJson не зможе його прочитати
      // (json['id'] as String кине TypeCastError на null і увесь стрім списків зламається).
      await ref.update({'id': ref.id});
      return;
    }
    await _tackle.doc(owned.first.id).update({'tripsCount': FieldValue.increment(1)});
  }

  @override
  Future<void> decrementTripsCount(String name, String userId) async {
    final snap = await _tackle
        .where('name', isEqualTo: name)
        .where('userId', isEqualTo: userId)
        .get();
    final owned = snap.docs.where((d) => d.data()['userId'] == userId).toList();
    if (owned.isEmpty) return;
    await _tackle.doc(owned.first.id).update({'tripsCount': FieldValue.increment(-1)});
  }
}
