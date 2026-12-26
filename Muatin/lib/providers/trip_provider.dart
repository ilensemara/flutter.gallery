import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';
import '../services/database_service.dart';

/// State management dan logika inti perhitungan bagasi Muatin.
class TripProvider extends ChangeNotifier {
  final DatabaseService _db;

  TripProvider({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  List<Trip> _trips = [];
  final Map<int, List<Bag>> _bagsByTrip = {};
  final Map<int, List<Item>> _itemsByBag = {};
  bool _isLoading = false;

  static const String _settingsKey = 'muatin_settings_v1';

  // Pengaturan aplikasi (Pengaturan screen)
  bool _useLbs = false;
  double _defaultBagasiLimit = 20.0;
  double _defaultKabinLimit = 7.0;
  bool _isDarkMode = false;
  int? _activeTripId;

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_settingsKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _useLbs = data['useLbs'] as bool? ?? false;
      _defaultBagasiLimit =
          (data['defaultBagasiLimit'] as num?)?.toDouble() ?? 20.0;
      _defaultKabinLimit =
          (data['defaultKabinLimit'] as num?)?.toDouble() ?? 7.0;
      _isDarkMode = data['isDarkMode'] as bool? ?? false;
    } catch (_) {}
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _settingsKey,
        jsonEncode({
          'useLbs': _useLbs,
          'defaultBagasiLimit': _defaultBagasiLimit,
          'defaultKabinLimit': _defaultKabinLimit,
          'isDarkMode': _isDarkMode,
        }),
      );
    } catch (_) {}
  }

  List<Trip> get trips => List.unmodifiable(_trips);
  bool get isLoading => _isLoading;
  bool get useLbs => _useLbs;
  double get defaultBagasiLimit => _defaultBagasiLimit;
  double get defaultKabinLimit => _defaultKabinLimit;
  bool get isDarkMode => _isDarkMode;

  Trip? get activeTrip {
    if (_trips.isEmpty) return null;
    if (_activeTripId != null) {
      for (final t in _trips) {
        if (t.id == _activeTripId) return t;
      }
    }
    return _trips.first;
  }

  void setActiveTrip(int tripId) {
    _activeTripId = tripId;
    notifyListeners();
  }

  void setUseLbs(bool value) {
    _useLbs = value;
    _saveSettings();
    notifyListeners();
  }

  void setDefaultBagasiLimit(double value) {
    if (value >= 1 && value <= 50) {
      _defaultBagasiLimit = value;
      _saveSettings();
      notifyListeners();
    }
  }

  void setDefaultKabinLimit(double value) {
    if (value >= 1 && value <= 25) {
      _defaultKabinLimit = value;
      _saveSettings();
      notifyListeners();
    }
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    _saveSettings();
    notifyListeners();
  }

  List<Bag> bagsForTrip(int tripId) =>
      List.unmodifiable(_bagsByTrip[tripId] ?? const []);

  List<Item> itemsForBag(int bagId) =>
      List.unmodifiable(_itemsByBag[bagId] ?? const []);

  List<Item> allItemsForTrip(int tripId) {
    final bags = bagsForTrip(tripId);
    final result = <Item>[];
    for (final bag in bags) {
      if (bag.id != null) {
        result.addAll(itemsForBag(bag.id!));
      }
    }
    return result;
  }

  // ==================== LOGIKA INTI (SESUAI BLUEPRINT) ====================

  static double totalBerat(List<Item> items) =>
      items.fold(0.0, (sum, item) => sum + item.weightKg);

  static double sisaBagasi(Bag bag, List<Item> items) =>
      bag.limitKg - totalBerat(items);

  static String status(Bag bag, List<Item> items) {
    if (bag.limitKg <= 0) return 'kelebihan';
    final rasio = totalBerat(items) / bag.limitKg;
    if (rasio > 1.0 + 1e-9) return 'kelebihan'; // merah
    if (rasio >= 0.8 - 1e-9) return 'hampir penuh'; // kuning
    return 'aman'; // hijau
  }

  /// Simulasi: hitung sisa bagasi tanpa menyimpan barang baru ke database.
  static double sisaSetelahBeli(Bag bag, List<Item> items, double beratBaru) =>
      sisaBagasi(bag, items) - beratBaru;

  static String statusSetelahBeli(
    Bag bag,
    List<Item> items,
    double beratBaru,
  ) {
    if (bag.limitKg <= 0) return 'kelebihan';
    final totalBaru = totalBerat(items) + beratBaru;
    final rasio = totalBaru / bag.limitKg;
    if (rasio > 1.0 + 1e-9) return 'kelebihan';
    if (rasio >= 0.8 - 1e-9) return 'hampir penuh';
    return 'aman';
  }

  /// Saran barang yang dikeluarkan saat kelebihan:
  /// Urutkan dari prioritas terendah (angka 3 -> 2 -> 1), lalu terberat dulu.
  /// Ambil satu per satu sampai kelebihannya hilang.
  static List<Item> saranBarangDikeluarkan(
    Bag bag,
    List<Item> items, {
    double beratBaru = 0.0,
  }) {
    final kelebihan = (totalBerat(items) + beratBaru) - bag.limitKg;
    if (kelebihan <= 1e-9) return const [];

    final kandidat = List<Item>.from(items)
      ..sort((a, b) {
        final byPriority = b.priority.compareTo(a.priority);
        if (byPriority != 0) return byPriority;
        return b.weightKg.compareTo(a.weightKg);
      });

    final saran = <Item>[];
    var terkumpul = 0.0;
    for (final item in kandidat) {
      saran.add(item);
      terkumpul += item.weightKg;
      if (terkumpul + 1e-9 >= kelebihan) break;
    }
    return saran;
  }

  // ==================== OPERASI DATA LOKAL ====================

  Future<void> loadTrips() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _loadSettings();
      _trips = await _db.getTrips();
      for (final trip in _trips) {
        if (trip.id != null) {
          await _loadBagsInternal(trip.id!);
        }
      }
      if (_trips.isNotEmpty && _activeTripId == null) {
        _activeTripId = _trips.first.id;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadBagsInternal(int tripId) async {
    final bags = await _db.getBagsForTrip(tripId);
    _bagsByTrip[tripId] = bags;
    for (final bag in bags) {
      if (bag.id != null) {
        _itemsByBag[bag.id!] = await _db.getItemsForBag(bag.id!);
      }
    }
  }

  Future<void> loadTripDetails(int tripId) async {
    await _loadBagsInternal(tripId);
    notifyListeners();
  }

  Future<Trip> addTrip(
    Trip trip, {
    double? defaultBagasiLimit,
    double? defaultKabinLimit,
  }) async {
    final bagasiLimit = defaultBagasiLimit ?? _defaultBagasiLimit;
    final kabinLimit = defaultKabinLimit ?? _defaultKabinLimit;

    final id = await _db.insertTrip(trip);
    final savedTrip = trip.copyWith(id: id);

    if (bagasiLimit > 0) {
      await _db.insertBag(
        Bag(
          tripId: id,
          name: 'Koper Bagasi',
          type: Bag.typeBagasi,
          limitKg: bagasiLimit,
        ),
      );
    }
    if (kabinLimit > 0) {
      await _db.insertBag(
        Bag(
          tripId: id,
          name: 'Tas Kabin',
          type: Bag.typeKabin,
          limitKg: kabinLimit,
        ),
      );
    }

    _activeTripId = id;
    await loadTrips();
    return savedTrip;
  }

  Future<void> updateTrip(Trip trip) async {
    await _db.updateTrip(trip);
    await loadTrips();
  }

  Future<void> toggleTripCompleted(Trip trip) async {
    await updateTrip(trip.copyWith(isCompleted: !trip.isCompleted));
  }

  Future<void> deleteTrip(int tripId) async {
    final bags = _bagsByTrip[tripId] ?? const [];
    for (final bag in bags) {
      if (bag.id != null) _itemsByBag.remove(bag.id);
    }
    _bagsByTrip.remove(tripId);
    await _db.deleteTrip(tripId);
    _trips.removeWhere((t) => t.id == tripId);
    if (_activeTripId == tripId) {
      _activeTripId = _trips.isNotEmpty ? _trips.first.id : null;
    }
    notifyListeners();
  }

  Future<Bag> addBag(Bag bag) async {
    final id = await _db.insertBag(bag);
    final saved = bag.copyWith(id: id);
    await _loadBagsInternal(bag.tripId);
    notifyListeners();
    return saved;
  }

  Future<void> updateBag(Bag bag) async {
    await _db.updateBag(bag);
    await _loadBagsInternal(bag.tripId);
    notifyListeners();
  }

  Future<void> deleteBag(Bag bag) async {
    if (bag.id == null) return;
    await _db.deleteBag(bag.id!);
    _itemsByBag.remove(bag.id);
    await _loadBagsInternal(bag.tripId);
    notifyListeners();
  }

  Future<Item> addItem(Item item) async {
    final id = await _db.insertItem(item);
    final saved = item.copyWith(id: id);
    _itemsByBag[item.bagId] = await _db.getItemsForBag(item.bagId);
    notifyListeners();
    return saved;
  }

  Future<void> updateItem(Item item) async {
    await _db.updateItem(item);
    _itemsByBag[item.bagId] = await _db.getItemsForBag(item.bagId);
    notifyListeners();
  }

  Future<void> toggleItemPacked(Item item) async {
    await updateItem(item.copyWith(isPacked: !item.isPacked));
  }

  Future<void> deleteItem(Item item) async {
    if (item.id == null) return;
    await _db.deleteItem(item.id!);
    _itemsByBag[item.bagId] = await _db.getItemsForBag(item.bagId);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    await _db.deleteAllData();
    _trips.clear();
    _bagsByTrip.clear();
    _itemsByBag.clear();
    _activeTripId = null;
    notifyListeners();
  }
}
