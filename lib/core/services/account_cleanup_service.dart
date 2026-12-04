import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/storage_repository.dart';

/// Повне видалення всіх даних одного користувача з усіх сховищ проєкту:
/// Firestore (профіль, виїзди, улови, водойми, снасті) та Supabase Storage (аватери).
///
/// ⚠️ Викликати **тільки поки користувач ще автентифікований**, тому що правила
/// безпеки Firestore дозволяють видаляти лише власні документи
/// (`userId == auth.uid`). Після видалення даних слід самому видалити
/// обліковий запис у Firebase Auth (`FirebaseAuth.instance.currentUser?.delete()`).
///
/// Якщо обліковий запис видалено з консолі Firebase (а не з додатка), клієнтська
/// частина це не відловить — для такого випадку потрібна хмарна функція
/// Firebase `onUserDeleted` (див. `functions/src/index.ts` у корені проєкту).
class AccountCleanupService {
  AccountCleanupService({
    FirebaseFirestore? firestore,
    StorageRepository? storage,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? SupabaseStorageRepository();

  final FirebaseFirestore _firestore;
  final StorageRepository _storage;

  /// Ліміт Firestore на одну партію операцій.
  static const int _batchSize = 500;

  /// Видаляє всі дані користувача з uid [uid].
  Future<void> deleteUserData(String uid) async {
    // 1. Профіль користувача.
    await _firestore.collection('users').doc(uid).delete();

    // 2. Виїзди та їхні улова (підколекція `trips/{tripId}/catches`).
    await _deleteByUserId(
      'trips',
      uid,
      onDoc: (tripDoc) async {
        final catches = await _firestore
            .collection('trips')
            .doc(tripDoc.id)
            .collection('catches')
            .get();
        if (catches.docs.isNotEmpty) {
          final batch = _firestore.batch();
          for (final doc in catches.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      },
    );

    // 3. Водойми.
    await _deleteByUserId('water_bodies', uid);

    // 4. Снасті.
    await _deleteByUserId('tackle', uid);

    // 5. Аватери у Supabase Storage (bucket `photos`, префікс `photos/$uid/`).
    await _deleteAvatars(uid);
  }

  /// Видаляє всі документи з колекції [collection], у яких поле `userId`
  /// дорівнює [uid]. Документи видаляються партіями по 500 шт. (ліміт Firestore).
  Future<void> _deleteByUserId(
    String collection,
    String uid, {
    Future<void> Function(QueryDocumentSnapshot doc)? onDoc,
  }) async {
    var query = _firestore
        .collection(collection)
        .where('userId', isEqualTo: uid)
        .limit(_batchSize);

    while (true) {
      final snap = await query.get();
      if (snap.docs.isEmpty) break;

      for (final doc in snap.docs) {
        if (onDoc != null) await onDoc(doc);
      }

      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      if (snap.docs.length < _batchSize) break;
      query = _firestore
          .collection(collection)
          .where('userId', isEqualTo: uid)
          .startAfterDocument(snap.docs.last)
          .limit(_batchSize);
    }
  }

  /// Видаляє файли аватарів користувача з Supabase Storage.
  Future<void> _deleteAvatars(String uid) async {
    final paths = await _storage.listFiles('$uid/');
    if (paths.isEmpty) return;
    await _storage.deleteFiles(paths);
  }
}
