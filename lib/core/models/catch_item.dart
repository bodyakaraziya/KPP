import 'package:image_picker/image_picker.dart';

/// Окрема позиція улову у межах одного виїзду.
///
/// Зберігається у підколекції Firestore `trips/{tripId}/catches/{catchId}`.
///
/// Поле [imageFile] є тимчасовим (не зберігається у Firestore) і використовується
/// для відкладеного завантаження фото: фото підвантажується у Supabase Storage
/// лише при збереженні виїзду, а не одразу при виборі з галереї.
class CatchItem {
  final String id;
  final String tripId;
  final String fishName;
  final String weight;
  final String length;
  final String time;
  final String imageUrl;
  final XFile? imageFile;

  CatchItem({
    required this.id,
    required this.tripId,
    required this.fishName,
    required this.weight,
    required this.length,
    required this.time,
    this.imageUrl = '',
    this.imageFile,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'fishName': fishName,
        'weight': weight,
        'length': length,
        'time': time,
        'imageUrl': imageUrl,
      };

  factory CatchItem.fromJson(Map<String, dynamic> json) => CatchItem(
        id: json['id'] as String? ?? '',
        tripId: json['tripId'] as String? ?? '',
        fishName: json['fishName'] as String,
        weight: json['weight'] as String,
        length: json['length'] as String,
        time: json['time'] as String,
        imageUrl: json['imageUrl'] as String? ?? '',
      );

  /// Чисельне значення ваги для порівняння (кг).
  static double weightValue(String w) {
    final cleaned = w.replaceAll(RegExp(r'[^0-9,\.]'), '').replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Чисельне значення довжини для порівняння (см).
  static double lengthValue(String w) {
    final cleaned = w.replaceAll(RegExp(r'[^0-9,\.]'), '').replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0;
  }

  /// Вага з одиницею виміру (кг), без подвійного «кг».
  static String formatWeight(String w) {
    final trimmed = w.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.contains(RegExp(r'кг', caseSensitive: false))
        ? trimmed
        : '$trimmed кг';
  }

  /// Довжина з одиницею виміру (см), без подвійного «см».
  static String formatLength(String w) {
    final trimmed = w.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.contains(RegExp(r'см', caseSensitive: false))
        ? trimmed
        : '$trimmed см';
  }

  /// Позиція улову з найбільшою вагою (або null, якщо список порожній).
  static CatchItem? maxByWeight(List<CatchItem> items) {
    if (items.isEmpty) return null;
    return items.reduce((a, b) => weightValue(a.weight) >= weightValue(b.weight)
        ? a
        : b);
  }

  CatchItem copyWith({
    String? id,
    String? tripId,
    String? fishName,
    String? weight,
    String? length,
    String? time,
    String? imageUrl,
    XFile? imageFile,
  }) {
    return CatchItem(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      fishName: fishName ?? this.fishName,
      weight: weight ?? this.weight,
      length: length ?? this.length,
      time: time ?? this.time,
      imageUrl: imageUrl ?? this.imageUrl,
      imageFile: imageFile ?? this.imageFile,
    );
  }
}
