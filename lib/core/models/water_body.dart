/// Модель водойми (озеро, річка, затока тощо).
class WaterBody {
  final String id;
  final String userId; // власник запиру (опція А — персональний журнал)
  final String name;
  final String type;
  final String location;
  final String notes;
  final String imageUrl;
  final int tripsCount;

  WaterBody({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.location,
    required this.notes,
    required this.imageUrl,
    this.tripsCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'type': type,
        'location': location,
        'notes': notes,
        'imageUrl': imageUrl,
        'tripsCount': tripsCount,
      };

  factory WaterBody.fromJson(Map<String, dynamic> json) => WaterBody(
        id: json['id'] as String,
        userId: json['userId'] as String? ?? '',
        name: json['name'] as String,
        type: json['type'] as String,
        location: json['location'] as String,
        notes: json['notes'] as String,
        imageUrl: json['imageUrl'] as String,
        tripsCount: ((json['tripsCount'] as num?)?.toInt() ?? 0).clamp(0, 1000000),
      );

  WaterBody copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    String? location,
    String? notes,
    String? imageUrl,
    int? tripsCount,
  }) {
    return WaterBody(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      imageUrl: imageUrl ?? this.imageUrl,
      tripsCount: (tripsCount ?? this.tripsCount).clamp(0, 1000000),
    );
  }
}
