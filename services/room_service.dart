import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/room.dart';

/// All Firestore work for rooms lives here (the UI never touches Firestore).
class RoomService {
  RoomService._();
  static final RoomService instance = RoomService._();

  static const _timeout = Duration(seconds: 10);

  final CollectionReference<Map<String, dynamic>> _rooms = FirebaseFirestore
      .instance
      .collection('rooms');

  // ---------------- READ (live updates) ----------------
  Stream<List<Room>> watchRooms() {
    return _rooms.snapshots().map((snap) {
      final list = snap.docs.map(Room.fromDoc).toList();
      list.sort(_naturalCompare); // Room 2 comes before Room 10
      return list;
    });
  }

  // ---------------- CREATE ----------------
  Future<void> addRoom(Room room) async {
    await _rooms
        .add({...room.toMap(), 'createdAt': FieldValue.serverTimestamp()})
        .timeout(_timeout);
  }

  // ---------------- UPDATE ----------------
  Future<void> updateRoom(Room room) async {
    await _rooms.doc(room.id).update(room.toMap()).timeout(_timeout);
  }

  // ---------------- DELETE ----------------
  Future<void> deleteRoom(String id) async {
    await _rooms.doc(id).delete().timeout(_timeout);
  }

  /// Adds the 5 sample rooms in one go (used by the empty-state button).
  Future<void> seedSamples() async {
    final batch = FirebaseFirestore.instance.batch();
    const samples = [
      ['Room 1', 3000, true],
      ['Room 2', 3000, true],
      ['Room 3', 3500, false],
      ['Room 4', 3500, true],
      ['Room 5', 4000, false],
    ];
    for (final s in samples) {
      batch.set(_rooms.doc(), {
        'name': s[0],
        'rate': s[1],
        'occupied': s[2],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit().timeout(_timeout);
  }

  // Sorts "Room 2" before "Room 10"
  static int _naturalCompare(Room a, Room b) {
    int? num(String s) {
      final m = RegExp(r'\d+').firstMatch(s);
      return m == null ? null : int.tryParse(m.group(0)!);
    }

    final x = num(a.name);
    final y = num(b.name);
    if (x != null && y != null && x != y) return x.compareTo(y);
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }
}

/// Turns any error into a short message the user can understand.
String roomErrorMessage(Object e) {
  if (e is TimeoutException) {
    return 'Request timed out. Check your internet connection.';
  }
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. Check your Firestore rules.';
      case 'unavailable':
        return 'Cannot reach the server. Check your internet connection.';
      case 'not-found':
        return 'This room no longer exists.';
    }
    return e.message ?? 'Firestore error (${e.code}).';
  }
  return 'Something went wrong. Please try again.';
}
