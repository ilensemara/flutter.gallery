/// Model data untuk perjalanan (Trip).
class Trip {
  final int? id;
  final String name;
  final String destination;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCompleted;

  const Trip({
    this.id,
    required this.name,
    required this.destination,
    this.latitude,
    this.longitude,
    this.imageUrl,
    required this.startDate,
    required this.endDate,
    this.isCompleted = false,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  /// Bernilai true jika ditandai selesai manual atau tanggal pulang sudah lewat.
  bool get isFinished {
    if (isCompleted) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return endDate.isBefore(today);
  }

  Trip copyWith({
    int? id,
    String? name,
    String? destination,
    double? latitude,
    double? longitude,
    String? imageUrl,
    bool clearCoordinates = false,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCompleted,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      latitude: clearCoordinates ? null : (latitude ?? this.latitude),
      longitude: clearCoordinates ? null : (longitude ?? this.longitude),
      imageUrl: imageUrl ?? this.imageUrl,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'destination': destination,
      'latitude': latitude,
      'longitude': longitude,
      'image_url': imageUrl,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] as int?,
      name: map['name'] as String,
      destination: map['destination'] as String,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      imageUrl: map['image_url'] as String?,
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
    );
  }
}
