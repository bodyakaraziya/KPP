import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/models/water_body.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/repositories/water_body_repository.dart';
import '../../auth/repositories/auth_repository.dart';

/// Управляє списком водойм поточного користувача: завантаження з Firestore,
/// створення, редагування, видалення та фільтрація за типом (лаба №6).
/// Кожен користувач бачить лише свої записи (опція А).
class WaterBodiesProvider extends ChangeNotifier {
  final WaterBodyRepository _repository;
  final AuthRepository _authRepository;
  final StorageRepository _storageRepository;

  final List<WaterBody> _waterBodies = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<WaterBody>>? _bodiesSubscription;
  String? _currentUserId;
  bool _loading = false;
  String? _error;

  List<WaterBody> get waterBodies => List.unmodifiable(_waterBodies);
  List<WaterBody> get allWaterBodies => List.unmodifiable(_waterBodies);
  int get totalCount => _waterBodies.length;
  bool get isLoading => _loading;
  String? get error => _error;

  List<String> get types {
    final names = _waterBodies.map((w) => w.type).toSet().toList()..sort();
    return names;
  }

  WaterBodiesProvider(
    this._repository,
    this._authRepository,
    this._storageRepository,
  ) {
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        _currentUserId = user.uid;
        _bind(user.uid);
      } else {
        _currentUserId = null;
        _unbind();
      }
    });
  }

  void _bind(String userId) {
    _unbind();
    _setLoading(true);
    _bodiesSubscription = _repository.watchWaterBodies(userId).listen(
      (bodies) {
        _waterBodies
          ..clear()
          ..addAll(bodies);
        _setLoading(false);
      },
      onError: (e) {
        _error = 'Помилка завантаження водойм: $e';
        _setLoading(false);
      },
    );
  }

  Future<void> _unbind() async {
    await _bodiesSubscription?.cancel();
    _bodiesSubscription = null;
    _waterBodies.clear();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    if (value != null) notifyListeners();
  }

  Future<void> addWaterBody(WaterBody body) async {
    _setError(null);
    try {
      await _repository.addWaterBody(body);
    } catch (e) {
      _setError('Помилка збереження водойми: $e');
      rethrow;
    }
  }

  Future<void> updateWaterBody(String id, WaterBody updated) async {
    _setError(null);
    try {
      await _repository.updateWaterBody(updated);
    } catch (e) {
      _setError('Помилка оновлення водойми: $e');
      rethrow;
    }
  }

  Future<void> deleteWaterBody(String id) async {
    _setError(null);
    try {
      // Видаляємо фото водойми з Supabase Storage перед видаленням запису з Firestore.
      final body = await _repository.getWaterBody(id);
      if (body != null && body.imageUrl.isNotEmpty) {
        final path = _storagePathFromUrl(body.imageUrl);
        if (path != null) {
          try {
            await _storageRepository.deleteFile(path);
          } catch (_) {
            // Фото вже видалене або недоступне — продовжуємо.
          }
        }
      }

      await _repository.deleteWaterBody(id);
    } catch (e) {
      _setError('Помилка видалення водойми: $e');
      rethrow;
    }
  }

  /// Витягує об'єктний шлях файлу з публічного URL Supabase Storage.
  static String? _storagePathFromUrl(String url) {
    final marker = '/public/photos/';
    final idx = url.indexOf(marker);
    if (idx < 0) return null;
    return url.substring(idx + marker.length);
  }

  Future<void> incrementTripsCount(String name) async {
    _setError(null);
    try {
      final index = _waterBodies.indexWhere((wb) => wb.name == name);
      if (index == -1) {
        // Локального документу з такою назвою немає — оновлюємо тільки в Firestore.
        if (_currentUserId != null) {
          await _repository.incrementTripsCount(name, _currentUserId!);
        }
        notifyListeners();
        return;
      }
      final old = _waterBodies[index];
      _waterBodies[index] = old.copyWith(tripsCount: old.tripsCount + 1);
      notifyListeners();
      if (_currentUserId != null) {
        try {
          await _repository.incrementTripsCount(name, _currentUserId!);
        } catch (e) {
          // Відкат локальної зміни, якщо хмарне оновлення не вдалося.
          _waterBodies[index] = old;
          notifyListeners();
          rethrow;
        }
      }
      notifyListeners();
    } catch (e) {
      _setError('Помилка оновлення лічильника водойми: $e');
      rethrow;
    }
  }

  Future<void> decrementTripsCount(String name) async {
    _setError(null);
    try {
      final index = _waterBodies.indexWhere((wb) => wb.name == name);
      if (index == -1) {
        if (_currentUserId != null) {
          await _repository.decrementTripsCount(name, _currentUserId!);
        }
        notifyListeners();
        return;
      }
      final old = _waterBodies[index];
      final next = old.tripsCount > 0 ? old.tripsCount - 1 : 0;
      _waterBodies[index] = old.copyWith(tripsCount: next);
      notifyListeners();
      if (_currentUserId != null) {
        try {
          await _repository.decrementTripsCount(name, _currentUserId!);
        } catch (e) {
          _waterBodies[index] = old;
          notifyListeners();
          rethrow;
        }
      }
      notifyListeners();
    } catch (e) {
      _setError('Помилка оновлення лічильника водойми: $e');
      rethrow;
    }
  }

  List<WaterBody> filterWaterBodies({String? type}) {
    var result = _waterBodies;
    if (type != null && type.isNotEmpty) {
      result = result.where((w) => w.type == type).toList();
    }
    return result;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _bodiesSubscription?.cancel();
    super.dispose();
  }
}
