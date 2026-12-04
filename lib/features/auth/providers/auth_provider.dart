import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../../core/models/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Управляє станом автентифікації та профілю користувача (лаба №5, завдання 3.1–3.2).
/// Огортає AuthRepository та сповіщає віджети через ChangeNotifier.
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  User? _user;
  UserProfile? _profile;
  bool _loading = false;
  String? _error;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<Map<String, dynamic>?>? _profileSubscription;

  AuthProvider(this._repository) {
    final user = _repository.currentUser;
    _user = user;
    if (user != null) {
      _loadProfile(user.uid);
    }
    _listenAuth();
  }

  /// Геттери стану
  User? get user => _user;
  UserProfile? get profile => _profile;
  bool get isLoading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    if (value != null) notifyListeners();
  }

  /// Слухає зміни стану автентифікації Firebase.
  void _listenAuth() {
    _authSubscription = _repository.authStateChanges.listen((user) {
      _user = user;
      _error = null;
      if (user != null) {
        _loadProfile(user.uid);
      } else {
        _profile = null;
        _profileSubscription?.cancel();
        _profileSubscription = null;
      }
      notifyListeners();
    });
  }

  /// Підписка на оновлення профілю користувача у Firestore.
  ///
  /// Також виправляє розбіжності між Firebase Auth та Firestore:
  /// якщо в Firestore немає імені, але воно є в Firebase Auth — записуємо його
  /// у Firestore, і навпаки. Так імена зареєстрованих раніше користувачів
  /// (коли профіль ще не писався або ім'я втрачено) відновлюється автоматично
  /// при наступному вході.
  void _loadProfile(String uid) {
    _profileSubscription?.cancel();
    _profileSubscription = _repository.watchUserProfile(uid).listen((data) {
      final authName = (_user?.displayName ?? '').trim();
      String displayName;

      if (data != null) {
        final storedName = (data['displayName'] as String? ?? '').trim();
        if (storedName.isNotEmpty) {
          displayName = storedName;
          // Синхронізуємо ім'я у Firebase Auth, якщо там воно відсутнє або інше.
          if (authName.isEmpty || authName != storedName) {
            unawaited(_applyAuthDisplayName(storedName));
          }
        } else if (authName.isNotEmpty) {
          displayName = authName;
          // Профіль у Firestore існує, але без імені — дописуємо з Firebase Auth.
          unawaited(_saveDisplayNameToFirestore(authName));
        } else {
          displayName = 'Користувач';
        }
      } else if (authName.isNotEmpty) {
        // Профілю ще немає у Firestore — створюємо з ім'ям із Firebase Auth.
        displayName = authName;
        unawaited(_saveDisplayNameToFirestore(authName));
      } else {
        displayName = 'Користувач';
      }

      _profile = UserProfile(
        uid: uid,
        displayName: displayName,
        email: data != null ? data['email'] as String? : _user?.email,
        phone: data != null ? data['phone'] as String? : null,
        photoURL: (data != null && (data['photoURL'] as String? ?? '').isNotEmpty)
            ? data['photoURL'] as String
            : _user?.photoURL,
      );
      notifyListeners();
    });
  }

  /// Оновлює displayName в Firebase Auth (не блокує завантаження профілю).
  Future<void> _applyAuthDisplayName(String name) async {
    try {
      await _repository.updateProfile(displayName: name);
    } catch (_) {
      // Не блокуємо роботу програми через помилку синхронізації імені.
    }
  }

  /// Зберігає ім'я у Firestore-профілі (не блокує завантаження профілю).
  Future<void> _saveDisplayNameToFirestore(String name) async {
    try {
      await _repository.ensureProfileName(name);
    } catch (_) {
      // Не блокуємо роботу програми через помилку запису профілю.
    }
  }

  /// Вхід користувача.
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      await _repository.signIn(email: email, password: password);

      // Оновлюємо дані поточного користувача з Firebase, інакше emailVerified
      // може бути застарілим і користувача відразу розлогує, навіть якщо він
      // вже перейшов за посиланням із листа підтвердження.
      await _repository.reloadCurrentUser();

      // Синхронізуємо локального користувача з актуальними даними з Firebase.
      // reloadCurrentUser оновлює FirebaseAuth.currentUser, а AuthProvider._user
      // може залишатися застарілим (іншим об'єктом без displayName).
      _user = _repository.currentUser;

      // Примусово стягуємо ім'я з Firebase Auth у Firestore, щоб воно
      // з'явилося відразу після входу, а не лише після перезапуску додатка.
      try {
        final currentUser = _repository.currentUser;
        final displayName = currentUser?.displayName;
        if (currentUser != null && displayName != null && displayName.isNotEmpty) {
          await _repository.ensureProfileName(displayName);
          _profile = UserProfile(
            uid: currentUser.uid,
            displayName: displayName,
            email: currentUser.email,
            phone: null,
            photoURL: currentUser.photoURL,
          );
          notifyListeners();
        }
      } catch (_) {
        // Не блокуємо вхід через помилку синхронізації імені.
      }

      // Спроба входу в Supabase Auth (не блокує основний функціонал, потрібно лише для завантаження фото)
      try {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } catch (e) {
        debugPrint('Supabase sign-in failed: $e');
      }

      final user = _repository.currentUser;
      if (user != null && !user.emailVerified) {
        await _repository.signOut();
        _setError(
          'Пошту не підтверджено. Будь ласка, перевірте поштову скриньку та '
          'підтвердьте адресу електронної пошти перед входом.',
        );
      }
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
    } finally {
      _setLoading(false);
    }
  }

  /// Реєстрація нового користувача.
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      await _repository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );

      // Оновлюємо поточного користувача з Firebase, щоб displayName та
      // emailVerified були актуальними одразу після реєстрації. Інакше в цьому
      // ж сеансі може залишатися застарілий стан і ім'я показується як «Користувач»,
      // а зміни особистих даних/фото не застосовуються до перезапуску додатку.
      await _repository.reloadCurrentUser();

      // Захист: якщо ім'я не записалося у Firestore під час реєстрації
      // (помилка мережі, правила безпеки Firestore тощо), дописуємо його
      // з Firebase Auth. Якщо ім'я там уже є — зміни не буде.
      final current = _repository.currentUser;
      final name = current?.displayName;
      if (name != null && name.isNotEmpty) {
        unawaited(_repository.ensureProfileName(name));
      }

      // Також створюємо обліковий запис у Supabase Auth, щоб завантаження фото працювало
      // Не блокуємо основний реєстрацію, якщо Supabase Auth недоступний
      try {
        await Supabase.instance.client.auth.signUp(
          email: email,
          password: password,
        );
      } catch (e) {
        debugPrint('Supabase sign-up failed: $e');
      }
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
    } finally {
      _setLoading(false);
    }
  }

  /// Надсилає лист із посиланням для підтвердження адреси електронної пошти.
  Future<void> sendEmailVerification() async {
    _setLoading(true);
    _setError(null);
    try {
      await _repository.sendEmailVerification();
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
    } finally {
      _setLoading(false);
    }
  }

  /// Вихід із системи.
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _repository.signOut();
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
      _setLoading(false);
      return;
    }
    // Вихід із Supabase Auth не блокує основний вихід із системи
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      debugPrint('Supabase sign-out failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Оновлення особистих даних (ім'я, телефон, email).
  Future<void> updateProfile({
    String? displayName,
    String? phone,
    String? email,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      if (_user == null) throw Exception('Користувач не авторизований');
      // Ім'я беремо з Firestore-профілю (джерело істини), а не з заглушки,
      // інакше при збереженні без зміни імені у Firestore писалося «Користувач»,
      // що перезаписувало справжнє ім'я.
      final name = (displayName ?? _profile?.displayName ?? _user!.displayName ?? '').trim();
      if (name.isNotEmpty) {
        await _repository.saveProfileData(
          name: name,
          phone: phone ?? '',
          email: email,
        );
      } else {
        // Немає дійсного імені — не перезаписуємо існуюче у Firestore заглушкою.
        await _repository.saveProfileData(
          name: _user!.displayName ?? '',
          phone: phone ?? '',
          email: email,
        );
      }
      if (displayName != null) {
        await _repository.updateProfile(displayName: displayName);
      }
      // Оновлюємо профіль у пам'яті відразу, щоб зміни з'явилися без перезапуску.
      _profile = UserProfile(
        uid: _user!.uid,
        displayName: name.isNotEmpty ? name : (_profile?.displayName ?? _user!.displayName ?? ''),
        email: email ?? _profile?.email ?? _user!.email,
        phone: phone ?? _profile?.phone ?? '',
        photoURL: _profile?.photoURL ?? _user!.photoURL,
      );
      notifyListeners();
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
    } finally {
      _setLoading(false);
    }
  }

  /// Оновлення аватара. Помилка пробігає далі (rethrow), щоб викликаючий код
  /// міг показати реальне повідомлення та не видалити старий аватар, якщо
  /// новий photoURL не вдалося зберегти.
  Future<void> updateAvatar(String? photoURL) async {
    _setLoading(true);
    _setError(null);
    try {
      if (_user == null) throw Exception('Користувач не авторизований');
      await _repository.saveProfileAvatar(photoURL);
      // Примусово оновлюємо профіль у пам'яті, щоб аватар з'явився відразу,
      // а не лише після перезапуску додатка.
      if (_user != null) {
        _profile = UserProfile(
          uid: _user!.uid,
          displayName: _profile?.displayName ?? _user!.displayName ?? '',
          email: _profile?.email ?? _user!.email,
          phone: _profile?.phone,
          photoURL: photoURL,
        );
        notifyListeners();
      }
    } catch (e) {
      final errMsg = e.toString();
      const prefix = 'Exception: ';
      _setError(errMsg.startsWith(prefix) ? errMsg.substring(prefix.length) : errMsg);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _profileSubscription?.cancel();
    super.dispose();
  }
}
