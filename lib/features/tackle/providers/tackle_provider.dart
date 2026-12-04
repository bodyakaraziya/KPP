import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/models/tackle.dart';
import '../../../core/repositories/tackle_repository.dart';
import '../../auth/repositories/auth_repository.dart';

/// Управляє списком снастей поточного користувача: завантаження з Firestore,
/// створення, редагування, видалення та фільтрація за категорією (лаба №6).
/// Кожен користувач бачить лише свої записи (опція А).
class TackleProvider extends ChangeNotifier {
  final TackleRepository _repository;
  final AuthRepository _authRepository;

  final List<Tackle> _tackles = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Tackle>>? _tacklesSubscription;
  String? _currentUserId;
  bool _loading = false;
  String? _error;

  List<Tackle> get tackles => List.unmodifiable(_tackles);
  List<Tackle> get allTackles => List.unmodifiable(_tackles);
  bool get isLoading => _loading;
  String? get error => _error;

  List<String> get categories {
    final names = _tackles.map((t) => t.category).toSet().toList()..sort();
    return names;
  }

  TackleProvider(this._repository, this._authRepository) {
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
    _tacklesSubscription = _repository.watchTackle(userId).listen(
      (items) {
        _tackles
          ..clear()
          ..addAll(items);
        _setLoading(false);
      },
      onError: (e) {
        _error = 'Помилка завантаження снастей: $e';
        _setLoading(false);
      },
    );
  }

  Future<void> _unbind() async {
    await _tacklesSubscription?.cancel();
    _tacklesSubscription = null;
    _tackles.clear();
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

  Future<void> addTackle(Tackle item) async {
    _setError(null);
    try {
      await _repository.addTackle(item);
    } catch (e) {
      _setError('Помилка збереження снасті: $e');
      rethrow;
    }
  }

  Future<void> updateTackle(String id, Tackle updated) async {
    _setError(null);
    try {
      await _repository.updateTackle(updated);
    } catch (e) {
      _setError('Помилка оновлення снасті: $e');
      rethrow;
    }
  }

  Future<void> deleteTackle(String id) async {
    _setError(null);
    try {
      await _repository.deleteTackle(id);
    } catch (e) {
      _setError('Помилка видалення снасті: $e');
      rethrow;
    }
  }

  Future<void> incrementTripsCount(String name) async {
    _setError(null);
    try {
      final index = _tackles.indexWhere((t) => t.name == name);
      if (index == -1) {
        // Локального документу з такою назвою немає — оновлюємо тільки в Firestore.
        if (_currentUserId != null) {
          await _repository.incrementTripsCount(name, _currentUserId!);
        }
        notifyListeners();
        return;
      }
      final old = _tackles[index];
      _tackles[index] = old.copyWith(tripsCount: old.tripsCount + 1);
      notifyListeners();
      if (_currentUserId != null) {
        try {
          await _repository.incrementTripsCount(name, _currentUserId!);
        } catch (e) {
          // Відкат локальної зміни, якщо хмарне оновлення не вдалося.
          _tackles[index] = old;
          notifyListeners();
          rethrow;
        }
      }
      notifyListeners();
    } catch (e) {
      _setError('Помилка оновлення лічильника снасті: $e');
      rethrow;
    }
  }

  Future<void> decrementTripsCount(String name) async {
    _setError(null);
    try {
      final index = _tackles.indexWhere((t) => t.name == name);
      if (index == -1) {
        if (_currentUserId != null) {
          await _repository.decrementTripsCount(name, _currentUserId!);
        }
        notifyListeners();
        return;
      }
      final old = _tackles[index];
      final next = old.tripsCount > 0 ? old.tripsCount - 1 : 0;
      _tackles[index] = old.copyWith(tripsCount: next);
      notifyListeners();
      if (_currentUserId != null) {
        try {
          await _repository.decrementTripsCount(name, _currentUserId!);
        } catch (e) {
          _tackles[index] = old;
          notifyListeners();
          rethrow;
        }
      }
      notifyListeners();
    } catch (e) {
      _setError('Помилка оновлення лічильника снасті: $e');
      rethrow;
    }
  }

  List<Tackle> filterTackles({String? category, String? searchQuery}) {
    var result = _tackles;
    if (category != null && category.isNotEmpty) {
      result = result.where((t) => t.category == category).toList();
    }
    if ((searchQuery ?? '').isNotEmpty) {
      final q = searchQuery!.toLowerCase();
      result = result.where((t) => t.name.toLowerCase().contains(q)).toList();
    }
    return result;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _tacklesSubscription?.cancel();
    super.dispose();
  }
}
