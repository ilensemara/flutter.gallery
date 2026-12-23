/// Model data untuk barang bawaan (Item).
class Item {
  static const int priorityWajib = 1;
  static const int priorityPenting = 2;
  static const int priorityKalauAdaSisa = 3;

  final int? id;
  final int bagId;
  final String name;
  final double weightKg;
  final int priority;
  final bool isPacked;
  final bool isPlannedBuy;

  const Item({
    this.id,
    required this.bagId,
    required this.name,
    required this.weightKg,
    required this.priority,
    this.isPacked = false,
    this.isPlannedBuy = false,
  });

  String get priorityLabel {
    switch (priority) {
      case priorityWajib:
        return 'Wajib';
      case priorityPenting:
        return 'Penting';
      case priorityKalauAdaSisa:
      default:
        return 'Kalau ada sisa';
    }
  }

  String get kindLabel => isPlannedBuy ? 'Rencana beli' : 'Bawaan';

  Item copyWith({
    int? id,
    int? bagId,
    String? name,
    double? weightKg,
    int? priority,
    bool? isPacked,
    bool? isPlannedBuy,
  }) {
    return Item(
      id: id ?? this.id,
      bagId: bagId ?? this.bagId,
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      priority: priority ?? this.priority,
      isPacked: isPacked ?? this.isPacked,
      isPlannedBuy: isPlannedBuy ?? this.isPlannedBuy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'bag_id': bagId,
      'name': name,
      'weight_kg': weightKg,
      'priority': priority,
      'is_packed': isPacked ? 1 : 0,
      'is_planned_buy': isPlannedBuy ? 1 : 0,
    };
  }

  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'] as int?,
      bagId: map['bag_id'] as int,
      name: map['name'] as String,
      weightKg: (map['weight_kg'] as num).toDouble(),
      priority: map['priority'] as int,
      isPacked: (map['is_packed'] as int? ?? 0) == 1,
      isPlannedBuy: (map['is_planned_buy'] as int? ?? 0) == 1,
    );
  }
}
