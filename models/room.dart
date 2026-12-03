import 'package:cloud_firestore/cloud_firestore.dart';

/// A room document stored in the Firestore collection `rooms`.
///
/// Document fields:
///   name      (String)    e.g. "Room 1"
///   rate      (int)       monthly rent in pesos
///   occupied  (bool)      true = occupied, false = available
///   createdAt (Timestamp) set by the server when created
class Room {
  final String id; // Firestore document id
  final String name;
  final int rate;
  final bool occupied;

  const Room({
    required this.id,
    required this.name,
    required this.rate,
    required this.occupied,
  });

  /// Firestore document -> Room
  factory Room.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Room(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      rate: (d['rate'] as num?)?.toInt() ?? 0,
      occupied: (d['occupied'] as bool?) ?? false,
    );
  }

  /// Room -> Map that is saved in Firestore
  Map<String, dynamic> toMap() => {
    'name': name,
    'rate': rate,
    'occupied': occupied,
  };
}
