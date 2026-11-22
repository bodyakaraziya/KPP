/// Модель одного рибальського виїзду.
///
/// Улов більше не зберігається всередині документа виїзду — кожна позиція
/// улову lives у підколекції `trips/{tripId}/catches/{catchId}` (див.
/// [CatchItem] і [CatchRepository]).
class Trip {
  final String id;
  final String userId; // власник запису (для правила безпеки «лише свої дані»)
  final String waterBodyName;
  final String location;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String duration;
  final String temperature;
  final String weather;
  final String wind;
  final String pressure;
  final String imageUrl;
  final List<String> tackle;
  final List<String> fishNames; // види риби улову (для фільтрації без завантаження підколекції)
  final String maxWeightFishName; // назва риби із найбільшою вагою (для попереднього перегляду картки)
  final String maxWeight; // вага найвагомішої риби (для попереднього перегляду картки)
  final String notes;

  Trip({
    required this.id,
    required this.userId,
    required this.waterBodyName,
    required this.location,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.temperature,
    required this.weather,
    required this.wind,
    required this.pressure,
    required this.imageUrl,
    this.tackle = const [],
    this.fishNames = const [],
    this.maxWeightFishName = '',
    this.maxWeight = '',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'waterBodyName': waterBodyName,
        'location': location,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'duration': duration,
        'temperature': temperature,
        'weather': weather,
        'wind': wind,
        'pressure': pressure,
        'imageUrl': imageUrl,
        'tackle': tackle,
        'fishNames': fishNames,
        'maxWeightFishName': maxWeightFishName,
        'maxWeight': maxWeight,
        'notes': notes,
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        userId: json['userId'] as String? ?? '',
        waterBodyName: json['waterBodyName'] as String,
        location: json['location'] as String,
        date: DateTime.parse(json['date'] as String),
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
        duration: json['duration'] as String,
        temperature: json['temperature'] as String,
        weather: json['weather'] as String,
        wind: json['wind'] as String,
        pressure: json['pressure'] as String,
        imageUrl: json['imageUrl'] as String,
        tackle: List<String>.from(json['tackle'] as List? ?? []),
        fishNames: List<String>.from(json['fishNames'] as List? ?? []),
        maxWeightFishName: json['maxWeightFishName'] as String? ?? '',
        maxWeight: json['maxWeight'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}
