import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';
import 'firestore_service.dart';

/// Layanan database lokal untuk menyimpan perjalanan, tas, dan barang.
/// Android/Desktop memakai SQLite (`sqflite`), sedangkan Web memakai `SharedPreferences`
/// agar data tetap tersimpan dan sinkron meskipun halaman di-refresh.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  static const String _webStorageKey = 'muatin_web_db_v1';

  int _nextTripId = 1;
  int _nextBagId = 1;
  int _nextItemId = 1;
  final List<Trip> _webTrips = [];
  final List<Bag> _webBags = [];
  final List<Item> _webItems = [];
  bool _webLoaded = false;

  DatabaseService._internal();

  Future<void> _ensureWebLoaded() async {
    if (!kIsWeb || _webLoaded) return;
    _webLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webStorageKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _nextTripId = data['nextTripId'] as int? ?? 1;
      _nextBagId = data['nextBagId'] as int? ?? 1;
      _nextItemId = data['nextItemId'] as int? ?? 1;
      _webTrips
        ..clear()
        ..addAll(
          (data['trips'] as List<dynamic>? ?? const [])
              .map((e) => Trip.fromMap(e as Map<String, dynamic>)),
        );
      _webBags
        ..clear()
        ..addAll(
          (data['bags'] as List<dynamic>? ?? const [])
              .map((e) => Bag.fromMap(e as Map<String, dynamic>)),
        );
      _webItems
        ..clear()
        ..addAll(
          (data['items'] as List<dynamic>? ?? const [])
              .map((e) => Item.fromMap(e as Map<String, dynamic>)),
        );
    } catch (_) {
      // Abaikan jika storage corrupt
    }
  }

  Future<void> _persistWeb() async {
    if (!kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _webStorageKey,
        jsonEncode({
          'nextTripId': _nextTripId,
          'nextBagId': _nextBagId,
          'nextItemId': _nextItemId,
          'trips': _webTrips.map((t) => t.toMap()).toList(),
          'bags': _webBags.map((b) => b.toMap()).toList(),
          'items': _webItems.map((i) => i.toMap()).toList(),
        }),
      );
    } catch (_) {}
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'muatin.db');

    return openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE trips (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            destination TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            image_url TEXT,
            start_date TEXT NOT NULL,
            end_date TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE bags (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            trip_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            limit_kg REAL NOT NULL,
            FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bag_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            weight_kg REAL NOT NULL,
            priority INTEGER NOT NULL,
            is_packed INTEGER NOT NULL DEFAULT 0,
            is_planned_buy INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY (bag_id) REFERENCES bags(id) ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE items ADD COLUMN is_planned_buy INTEGER NOT NULL DEFAULT 0',
          );
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE trips ADD COLUMN image_url TEXT');
        }
        if (oldVersion < 4) {
          await db.execute(
            'ALTER TABLE trips ADD COLUMN is_completed INTEGER NOT NULL DEFAULT 0',
          );
        }
      },
    );
  }

  // ==================== TRIPS ====================

  Future<List<Trip>> getTrips() async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final list = List<Trip>.from(_webTrips)
        ..sort((a, b) => a.startDate.compareTo(b.startDate));
      return list;
    }
    final db = await database;
    final maps = await db.query('trips', orderBy: 'start_date ASC, id DESC');
    return maps.map(Trip.fromMap).toList();
  }

  Future<int> insertTrip(Trip trip) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final id = _nextTripId++;
      final saved = trip.copyWith(id: id);
      _webTrips.add(saved);
      await _persistWeb();
      await FirestoreService.instance.upsertTrip(saved);
      return id;
    }
    final db = await database;
    final id = await db.insert('trips', trip.toMap());
    await FirestoreService.instance.upsertTrip(trip.copyWith(id: id));
    return id;
  }

  Future<int> updateTrip(Trip trip) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final idx = _webTrips.indexWhere((t) => t.id == trip.id);
      if (idx != -1) _webTrips[idx] = trip;
      await _persistWeb();
      await FirestoreService.instance.upsertTrip(trip);
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    final count = await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
    await FirestoreService.instance.upsertTrip(trip);
    return count;
  }

  Future<int> deleteTrip(int id) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final bagIds = _webBags
          .where((b) => b.tripId == id)
          .map((b) => b.id)
          .toSet();
      _webItems.removeWhere((i) => bagIds.contains(i.bagId));
      _webBags.removeWhere((b) => b.tripId == id);
      _webTrips.removeWhere((t) => t.id == id);
      await _persistWeb();
      await FirestoreService.instance.deleteTrip(id);
      return 1;
    }
    final db = await database;
    final count = await db.delete('trips', where: 'id = ?', whereArgs: [id]);
    await FirestoreService.instance.deleteTrip(id);
    return count;
  }

  // ==================== BAGS ====================

  Future<List<Bag>> getBagsForTrip(int tripId) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      return _webBags.where((b) => b.tripId == tripId).toList();
    }
    final db = await database;
    final maps = await db.query(
      'bags',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'id ASC',
    );
    return maps.map(Bag.fromMap).toList();
  }

  Future<int> insertBag(Bag bag) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final id = _nextBagId++;
      final saved = bag.copyWith(id: id);
      _webBags.add(saved);
      await _persistWeb();
      await FirestoreService.instance.upsertBag(saved);
      return id;
    }
    final db = await database;
    final id = await db.insert('bags', bag.toMap());
    await FirestoreService.instance.upsertBag(bag.copyWith(id: id));
    return id;
  }

  Future<int> updateBag(Bag bag) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final idx = _webBags.indexWhere((b) => b.id == bag.id);
      if (idx != -1) _webBags[idx] = bag;
      await _persistWeb();
      await FirestoreService.instance.upsertBag(bag);
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    final count = await db.update(
      'bags',
      bag.toMap(),
      where: 'id = ?',
      whereArgs: [bag.id],
    );
    await FirestoreService.instance.upsertBag(bag);
    return count;
  }

  Future<int> deleteBag(int id) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webItems.removeWhere((i) => i.bagId == id);
      _webBags.removeWhere((b) => b.id == id);
      await _persistWeb();
      await FirestoreService.instance.deleteBag(id);
      return 1;
    }
    final db = await database;
    final count = await db.delete('bags', where: 'id = ?', whereArgs: [id]);
    await FirestoreService.instance.deleteBag(id);
    return count;
  }

  // ==================== ITEMS ====================

  Future<List<Item>> getItemsForBag(int bagId) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final list = _webItems.where((i) => i.bagId == bagId).toList()
        ..sort((a, b) {
          final byP = a.priority.compareTo(b.priority);
          if (byP != 0) return byP;
          return b.weightKg.compareTo(a.weightKg);
        });
      return list;
    }
    final db = await database;
    final maps = await db.query(
      'items',
      where: 'bag_id = ?',
      whereArgs: [bagId],
      orderBy: 'priority ASC, weight_kg DESC, id ASC',
    );
    return maps.map(Item.fromMap).toList();
  }

  Future<int> insertItem(Item item) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final id = _nextItemId++;
      final saved = item.copyWith(id: id);
      _webItems.add(saved);
      await _persistWeb();
      await FirestoreService.instance.upsertItem(saved);
      return id;
    }
    final db = await database;
    final id = await db.insert('items', item.toMap());
    await FirestoreService.instance.upsertItem(item.copyWith(id: id));
    return id;
  }

  Future<int> updateItem(Item item) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      final idx = _webItems.indexWhere((i) => i.id == item.id);
      if (idx != -1) _webItems[idx] = item;
      await _persistWeb();
      await FirestoreService.instance.upsertItem(item);
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    final count = await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
    await FirestoreService.instance.upsertItem(item);
    return count;
  }

  Future<int> deleteItem(int id) async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webItems.removeWhere((i) => i.id == id);
      await _persistWeb();
      await FirestoreService.instance.deleteItem(id);
      return 1;
    }
    final db = await database;
    final count = await db.delete('items', where: 'id = ?', whereArgs: [id]);
    await FirestoreService.instance.deleteItem(id);
    return count;
  }

  Future<void> deleteAllData() async {
    if (kIsWeb) {
      await _ensureWebLoaded();
      _webItems.clear();
      _webBags.clear();
      _webTrips.clear();
      await _persistWeb();
      await FirestoreService.instance.clearAllUserData();
      return;
    }
    final db = await database;
    await db.delete('items');
    await db.delete('bags');
    await db.delete('trips');
    await FirestoreService.instance.clearAllUserData();
  }
}
