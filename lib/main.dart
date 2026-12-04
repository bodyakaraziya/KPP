import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/repositories/catch_repository.dart';
import 'core/repositories/storage_repository.dart';
import 'core/repositories/tackle_repository.dart';
import 'core/repositories/trip_repository.dart';
import 'core/repositories/water_body_repository.dart';
import 'core/services/local_storage_service.dart';
import 'firebase_options.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/profile/providers/settings_provider.dart';
import 'features/tackle/providers/tackle_provider.dart';
import 'features/trips/providers/trips_provider.dart';
import 'features/water_bodies/providers/water_bodies_provider.dart';

const String kSupabaseUrl = 'https://whynvvhnovixhzecyxmz.supabase.co';
const String kSupabaseAnonKey = 'sb_publishable_OzIOOjzmDjAqcqsfHfW1dA_Yf8yBYqG';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Ініціалізація локального сховища налаштувань (SharedPreferences)
  await LocalStorageService.init();

  // Ініціалізація Firebase (Auth + Firestore)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Конфігурація середовища (dev / prod)
  debugPrint(
    'FishLog environment: ${AppConfig.env} '
    '(api: ${AppConfig.apiBaseUrl}, logging: ${AppConfig.enableLogging})',
  );

  // Ініціалізація Supabase Storage (фото уловів)
  await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseAnonKey);

  // Перехоплення помилок Flutter для Crashlytics
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };

  // Перехоплення асинхронних помилок платформи для Crashlytics
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // Фіксація запуску додатку у Firebase Analytics
  await FirebaseAnalytics.instance.logAppOpen();

  final authRepository = AuthRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              TripsProvider(
                FirestoreTripRepository(),
                FirestoreCatchRepository(),
                authRepository,
                SupabaseStorageRepository(),
              ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              WaterBodiesProvider(
                FirestoreWaterBodyRepository(),
                authRepository,
                SupabaseStorageRepository(),
              ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              TackleProvider(FirestoreTackleRepository(), authRepository),
        ),
        Provider<StorageRepository>(create: (_) => SupabaseStorageRepository()),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(LocalStorageService()),
        ),
      ],
      child: const FishLogApp(),
    ),
  );
}
