import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';

/// Layanan sinkronisasi Cloud Firestore untuk perjalanan, tas, dan barang.
/// Struktur koleksi: `users/{uid}/trips/{tripId}`, `bags/{bagId}`, `items/{itemId}`.
class FirestoreService {
  static final FirestoreService instance = FirestoreService._internal();

  FirestoreService._internal();

  bool get isAvailable {
    try {
      return Firebase.apps.isNotEmpty &&
          FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  String? get _uid {
    try {
      if (Firebase.apps.isEmpty) return null;
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<void> saveUserProfile({
    required String name,
    required String email,
    required int avatarIndex,
    String? photoBase64,
  }) async {
    final doc = _userDoc;
    if (doc == null) return;
    try {
      await doc.set({
        'name': name,
        'email': email,
        'avatar_index': avatarIndex,
        'photo_base64': photoBase64,
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  // ==================== TRIPS ====================

  Future<void> upsertTrip(Trip trip) async {
    final doc = _userDoc;
    if (doc == null || trip.id == null) return;
    try {
      await doc
          .collection('trips')
          .doc(trip.id.toString())
          .set(trip.toMap(), SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> deleteTrip(int tripId) async {
    final doc = _userDoc;
    if (doc == null) return;
    try {
      await doc.collection('trips').doc(tripId.toString()).delete();
    } catch (_) {}
  }

  // ==================== BAGS ====================

  Future<void> upsertBag(Bag bag) async {
    final doc = _userDoc;
    if (doc == null || bag.id == null) return;
    try {
      await doc
          .collection('bags')
          .doc(bag.id.toString())
          .set(bag.toMap(), SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> deleteBag(int bagId) async {
    final doc = _userDoc;
    if (doc == null) return;
    try {
      await doc.collection('bags').doc(bagId.toString()).delete();
    } catch (_) {}
  }

  // ==================== ITEMS ====================

  Future<void> upsertItem(Item item) async {
    final doc = _userDoc;
    if (doc == null || item.id == null) return;
    try {
      await doc
          .collection('items')
          .doc(item.id.toString())
          .set(item.toMap(), SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> deleteItem(int itemId) async {
    final doc = _userDoc;
    if (doc == null) return;
    try {
      await doc.collection('items').doc(itemId.toString()).delete();
    } catch (_) {}
  }

  Future<void> clearAllUserData() async {
    final doc = _userDoc;
    if (doc == null) return;
    try {
      for (final col in ['items', 'bags', 'trips']) {
        final snap = await doc.collection(col).get();
        for (final d in snap.docs) {
          await d.reference.delete();
        }
      }
    } catch (_) {}
  }
}
