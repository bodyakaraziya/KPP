import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/models/catch_item.dart';
import '../../../core/models/trip.dart';
import '../../../core/repositories/catch_repository.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/repositories/trip_repository.dart';
import '../../auth/repositories/auth_repository.dart';

/// Управляє списком виїздів поточного користувача: завантаження з Firestore,
/// створення, редагування, видалення, фільтрація та сортування (лаба №6).
///
/// Підписка на дані автоматично прив'язується до стану автентифікації:
/// кожен користувач бачить лише свої записи (опція А).
class TripsProvider extends ChangeNotifier {
  final TripRepository _repository;
  final CatchRepository _catchRepository;
  final AuthRepository _authRepository;
  final StorageRepository _storageRepository;

  final List<Trip> _trips = [];
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<Trip>>? _tripsSubscription;
  bool _loading = false;
  String? _error;

  /// Повний список виїздів поточного користувача.
  List<Trip> get trips => List.unmodifiable(_trips);
  bool get isLoading => _loading;
  String? get error => _error;

  /// Унікальні види риби для фільтра (рахується з поточного списку).
  List<String> get fishTypes {
    final types = _trips.expand((t) => t.fishNames).toSet().toList()..sort();
    return types;
  }

  /// Загальна кількість виїздів.
  int get tripsCount => _trips.length;

  /// Кількість унікальних видів риби.
  int get speciesCount => fishTypes.length;

  /// Зміна версії при додаванні/оновленні/видаленні улову — використовується
  /// для тригера перерахування статистики на екранах.
  int _catchUpdateVersion = 0;
  int get catchUpdateVersion => _catchUpdateVersion;

  /// Загальна вага улову по всіх виїздах (кг).
  Future<double> getTotalCatchWeight() async {
    double total = 0;
    for (final trip in _trips) {
      try {
        final catches = await _catchRepository.getCatches(trip.id);
        for (final c in catches) {
          total += CatchItem.weightValue(c.weight);
        }
      } catch (_) {
        // Пропускаємо помилки завантаження улову окремих виїздів.
      }
    }
    return total;
  }

  /// Вага найвагомішої окремої риби (найкращий трофей) по всіх виїздах (кг).
  Future<double> getBestCatchWeight() async {
    double best = 0;
    for (final trip in _trips) {
      try {
        final catches = await _catchRepository.getCatches(trip.id);
        for (final c in catches) {
          final w = CatchItem.weightValue(c.weight);
          if (w > best) best = w;
        }
      } catch (_) {
        // Пропускаємо помилки завантаження улову окремих виїздів.
      }
    }
    return best;
  }

  /// Унікальні назви водойм для випадаючого фільтра.
  List<String> get waterBodies {
    final names = _trips.map((t) => t.waterBodyName).toSet().toList()..sort();
    return names;
  }

  TripsProvider(
    this._repository,
    this._catchRepository,
    this._authRepository,
    this._storageRepository,
  ) {
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      if (user != null) {
        _bind(user.uid);
      } else {
        _unbind();
      }
    });
  }

  void _bind(String userId) {
    _unbind();
    _setLoading(true);
    _tripsSubscription = _repository.watchTrips(userId).listen(
      (trips) {
        _trips
          ..clear()
          ..addAll(trips);
        _setLoading(false);
      },
      onError: (e) {
        _error = 'Помилка завантаження виїздів: $e';
        _setLoading(false);
      },
    );
  }

  Future<void> _unbind() async {
    await _tripsSubscription?.cancel();
    _tripsSubscription = null;
    _trips.clear();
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

  String _fishName(Trip t) => t.fishNames.isNotEmpty ? t.fishNames.first : '';

  /// Додати новий виїзд.
  Future<void> addTrip(Trip trip) async {
    _setError(null);
    try {
      await _repository.addTrip(trip);
    } catch (e) {
      _setError('Помилка збереження виїзду: $e');
      rethrow;
    }
  }

  /// Редагувати існуючий виїзд за id.
  Future<void> updateTrip(String id, Trip updated) async {
    _setError(null);
    try {
      await _repository.updateTrip(updated);
    } catch (e) {
      _setError('Помилка оновлення виїзду: $e');
      rethrow;
    }
  }

  /// Видалити виїзд за id разом з усіма фото улову з хмарного сховища.
  Future<void> deleteTrip(String id) async {
    _setError(null);
    try {
      // Збираємо посилання на фото улову перед видаленням записів із Firestore.
      final catches = await _catchRepository.getCatches(id);

      // Видаляємо сам виїзд і його улов із Firestore (включаючи документи підколекції catches).
      await _repository.deleteTrip(id);

      // Видаляємо файли фото з Supabase Storage.
      // Помилки видалення файлів не блокують видалення виїзду.
      for (final c in catches) {
        final path = storagePathFromUrl(c.imageUrl);
        if (path != null) {
          try {
            await _storageRepository.deleteFile(path);
          } catch (_) {
            // Фото вже видалене або недоступне — продовжуємо.
          }
        }
      }
    } catch (e) {
      _setError('Помилка видалення виїзду: $e');
      rethrow;
    }
  }

  /// Витягує об'єктний шлях файлу з публічного URL Supabase Storage.
  /// Формат URL: https://{project}.supabase.co/storage/v1/object/public/photos/{path}
  static String? storagePathFromUrl(String url) {
    final marker = '/public/photos/';
    final idx = url.indexOf(marker);
    if (idx < 0) return null;
    return url.substring(idx + marker.length);
  }

  /// Подивитися улов виїзду (підколекція `trips/{tripId}/catches`).
  Stream<List<CatchItem>> watchCatches(String tripId) =>
      _catchRepository.watchCatches(tripId);

  /// Отримати улов виїзду за раз.
  Future<List<CatchItem>> getCatches(String tripId) =>
      _catchRepository.getCatches(tripId);

  /// Додати позицію улову до виїзду.
  Future<void> addCatch(String tripId, CatchItem catchItem) async {
    _setError(null);
    try {
      await _catchRepository.addCatch(tripId, catchItem);
      _catchUpdateVersion++;
      notifyListeners();
    } catch (e) {
      _setError('Помилка збереження улову: $e');
      rethrow;
    }
  }

  /// Оновити позицію улову.
  Future<void> updateCatch(String tripId, CatchItem catchItem) async {
    _setError(null);
    try {
      await _catchRepository.updateCatch(tripId, catchItem);
      _catchUpdateVersion++;
      notifyListeners();
    } catch (e) {
      _setError('Помилка оновлення улову: $e');
      rethrow;
    }
  }

  /// Видалити позицію улову разом із її фото з хмарного сховища.
  Future<void> deleteCatch(String tripId, String catchId) async {
    _setError(null);
    try {
      // Отримуємо посилання на фото до видалення документу з Firestore.
      final catches = await _catchRepository.getCatches(tripId);
      CatchItem? item;
      for (final c in catches) {
        if (c.id == catchId) {
          item = c;
          break;
        }
      }
      final path = item != null ? storagePathFromUrl(item.imageUrl) : null;

      await _catchRepository.deleteCatch(tripId, catchId);

      // Видаляємо файл фото з Supabase Storage.
      // Помилки видалення файлу не блокують видалення позиції улову.
      if (path != null) {
        try {
          await _storageRepository.deleteFile(path);
        } catch (_) {
          // Фото вже видалене або недоступне — продовжуємо.
        }
      }
      _catchUpdateVersion++;
      notifyListeners();
    } catch (e) {
      _setError('Помилка видалення улову: $e');
      rethrow;
    }
  }

  /// Фільтрує та сортує виїзди за вказаними параметрами.
  /// Не зберігає стан фільтра — кожен виклик повертає новий список.
  List<Trip> filterTrips({
    String? waterBody,
    String? period, // 'За тиждень' | 'За місяць' | 'За рік' | null
    String? fishType,
    DateTimeRange? dateRange,
    String? sortBy, // 'date' | 'location' | 'fish' | null
    bool ascending = true,
  }) {
    var result = _trips.where((t) {
      if (waterBody == null || waterBody.isEmpty) return true;
      return t.waterBodyName == waterBody;
    }).where((t) {
      if (period == null || period.isEmpty || period == 'За весь час') return true;
      final now = DateTime.now();
      DateTime cutoff;
      switch (period) {
        case 'За тиждень':
          cutoff = now.subtract(const Duration(days: 7));
          break;
        case 'За місяць':
          cutoff = now.subtract(const Duration(days: 30));
          break;
        case 'За рік':
          cutoff = now.subtract(const Duration(days: 365));
          break;
        default:
          return true;
      }
      return t.date.isAfter(cutoff);
    }).where((t) {
      if (fishType == null || fishType.isEmpty || fishType == 'Усі види') return true;
      return t.fishNames.contains(fishType);
    }).where((t) {
      if (dateRange == null) return true;
      return !t.date.isBefore(dateRange.start) && !t.date.isAfter(dateRange.end);
    }).toList();

    if (sortBy != null) {
      result.sort((a, b) {
        int cmp;
        switch (sortBy) {
          case 'date':
            cmp = a.date.compareTo(b.date);
            break;
          case 'location':
            cmp = a.location.compareTo(b.location);
            break;
          case 'fish':
            cmp = _fishName(a).compareTo(_fishName(b));
            break;
          default:
            cmp = 0;
        }
        return ascending ? cmp : -cmp;
      });
    }
    return result;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _tripsSubscription?.cancel();
    super.dispose();
  }
}
