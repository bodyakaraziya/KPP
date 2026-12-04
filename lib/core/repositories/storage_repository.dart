import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Абстрактний репозиторій хмарного сховища файлів.
abstract class StorageRepository {
  /// Завантажує файл [file] і повертає публічне посилання на нього.
  Future<String> uploadFile(XFile file, String path);
  /// Повертає посилання на завантаження файлу за шляхом [path].
  Future<String> getDownloadUrl(String path);
  /// Видаляє файл за шляхом [path].
  Future<void> deleteFile(String path);
  /// Повертає повні шляхи до файлів у "директорії" [path] бакета.
  Future<List<String>> listFiles(String path);
  /// Видаляє кілька файлів за один раз (послідовно).
  Future<void> deleteFiles(List<String> paths);
}

/// Supabase Storage-реалізація [StorageRepository].
/// Завантажує файли у публічний bucket Supabase Storage.
class SupabaseStorageRepository implements StorageRepository {
  static const String _bucket = 'photos';

  final SupabaseClient _supabase;

  SupabaseStorageRepository({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  @override
  Future<String> uploadFile(XFile file, String path) async {
    final uploadFile = File(file.path);
    await _supabase.storage.from(_bucket).upload(
      path,
      uploadFile,
      fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
    );
    return _supabase.storage.from(_bucket).getPublicUrl(path);
  }

  @override
  Future<String> getDownloadUrl(String path) async =>
      _supabase.storage.from(_bucket).getPublicUrl(path);

  @override
  Future<void> deleteFile(String path) async =>
      _supabase.storage.from(_bucket).remove([path]);

  @override
  Future<List<String>> listFiles(String path) async {
    final normalized = path.isNotEmpty && !path.endsWith('/') ? '$path/' : path;
    final response = await _supabase.storage.from(_bucket).list(path: normalized);
    final files = response as List<dynamic>;
    return files
        .map((file) {
          final name = file.name as String?;
          if (name == null || name.isEmpty) return null;
          // Supabase може повертати як повний шлях, так і тільки ім'я файлу.
          return name.startsWith(normalized) ? name : '$normalized$name';
        })
        .whereType<String>()
        .toList();
  }

  @override
  Future<void> deleteFiles(List<String> paths) async {
    for (final path in paths) {
      await deleteFile(path);
    }
  }
}
