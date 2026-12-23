/// Model data untuk tas (Bag) dengan jenis bagasi atau kabin.
class Bag {
  static const String typeBagasi = 'bagasi';
  static const String typeKabin = 'kabin';

  final int? id;
  final int tripId;
  final String name;
  final String type;
  final double limitKg;

  const Bag({
    this.id,
    required this.tripId,
    required this.name,
    required this.type,
    required this.limitKg,
  });

  String get typeLabel => type == typeKabin ? 'Kabin' : 'Bagasi';

  Bag copyWith({
    int? id,
    int? tripId,
    String? name,
    String? type,
    double? limitKg,
  }) {
    return Bag(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      type: type ?? this.type,
      limitKg: limitKg ?? this.limitKg,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'trip_id': tripId,
      'name': name,
      'type': type,
      'limit_kg': limitKg,
    };
  }

  factory Bag.fromMap(Map<String, dynamic> map) {
    return Bag(
      id: map['id'] as int?,
      tripId: map['trip_id'] as int,
      name: map['name'] as String,
      type: map['type'] as String,
      limitKg: (map['limit_kg'] as num).toDouble(),
    );
  }
}
