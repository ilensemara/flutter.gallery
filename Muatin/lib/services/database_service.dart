import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';

/// Layanan database lokal SQLite untuk menyimpan perjalanan, tas, dan barang.
/// Saat dijalankan di Web untuk preview, menggunakan penyimpanan sementara di memori.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  // Fallback memori untuk preview Web (kIsWeb)
  int _nextTripId = 1;
  int _nextBagId = 1;
  int _nextItemId = 1;
  final List<Trip> _webTrips = [];
  final List<Bag> _webBags = [];
  final List<Item> _webItems = [];

  DatabaseService._internal();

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
      version: 2,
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
            start_date TEXT NOT NULL,
            end_date TEXT NOT NULL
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
      },
    );
  }

  // ==================== TRIPS ====================

  Future<List<Trip>> getTrips() async {
    if (kIsWeb) {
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
      final id = _nextTripId++;
      _webTrips.add(trip.copyWith(id: id));
      return id;
    }
    final db = await database;
    return db.insert('trips', trip.toMap());
  }

  Future<int> updateTrip(Trip trip) async {
    if (kIsWeb) {
      final idx = _webTrips.indexWhere((t) => t.id == trip.id);
      if (idx != -1) _webTrips[idx] = trip;
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    return db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  Future<int> deleteTrip(int id) async {
    if (kIsWeb) {
      final bagIds = _webBags
          .where((b) => b.tripId == id)
          .map((b) => b.id)
          .toSet();
      _webItems.removeWhere((i) => bagIds.contains(i.bagId));
      _webBags.removeWhere((b) => b.tripId == id);
      _webTrips.removeWhere((t) => t.id == id);
      return 1;
    }
    final db = await database;
    return db.delete('trips', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== BAGS ====================

  Future<List<Bag>> getBagsForTrip(int tripId) async {
    if (kIsWeb) {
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
      final id = _nextBagId++;
      _webBags.add(bag.copyWith(id: id));
      return id;
    }
    final db = await database;
    return db.insert('bags', bag.toMap());
  }

  Future<int> updateBag(Bag bag) async {
    if (kIsWeb) {
      final idx = _webBags.indexWhere((b) => b.id == bag.id);
      if (idx != -1) _webBags[idx] = bag;
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    return db.update(
      'bags',
      bag.toMap(),
      where: 'id = ?',
      whereArgs: [bag.id],
    );
  }

  Future<int> deleteBag(int id) async {
    if (kIsWeb) {
      _webItems.removeWhere((i) => i.bagId == id);
      _webBags.removeWhere((b) => b.id == id);
      return 1;
    }
    final db = await database;
    return db.delete('bags', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== ITEMS ====================

  Future<List<Item>> getItemsForBag(int bagId) async {
    if (kIsWeb) {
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
      final id = _nextItemId++;
      _webItems.add(item.copyWith(id: id));
      return id;
    }
    final db = await database;
    return db.insert('items', item.toMap());
  }

  Future<int> updateItem(Item item) async {
    if (kIsWeb) {
      final idx = _webItems.indexWhere((i) => i.id == item.id);
      if (idx != -1) _webItems[idx] = item;
      return idx != -1 ? 1 : 0;
    }
    final db = await database;
    return db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    if (kIsWeb) {
      _webItems.removeWhere((i) => i.id == id);
      return 1;
    }
    final db = await database;
    return db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllData() async {
    if (kIsWeb) {
      _webItems.clear();
      _webBags.clear();
      _webTrips.clear();
      return;
    }
    final db = await database;
    await db.delete('items');
    await db.delete('bags');
    await db.delete('trips');
  }
}
