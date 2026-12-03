import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/maintenance_request.dart';

class MaintenanceService {
  MaintenanceService._();

  static final MaintenanceService instance = MaintenanceService._();
  static const _timeout = Duration(seconds: 10);
  static const statuses = ['Pending', 'In progress', 'Done'];

  final CollectionReference<Map<String, dynamic>> _requests = FirebaseFirestore
      .instance
      .collection('maintenance_requests');

  Stream<List<MaintenanceRequest>> watchRequests() {
    return _requests
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(MaintenanceRequest.fromDoc).toList(),
        );
  }

  Future<void> addRequest({required String from, required String issue}) async {
    final requester = from.trim();
    final description = issue.trim();
    if (requester.isEmpty) {
      throw ArgumentError.value(from, 'from', 'Requester name is required.');
    }
    if (description.isEmpty || description.length > 500) {
      throw ArgumentError.value(
        issue,
        'issue',
        'Describe the issue using 1 to 500 characters.',
      );
    }

    await _requests
        .add({
          'from': requester,
          'issue': description,
          'status': statuses.first,
          'createdAt': FieldValue.serverTimestamp(),
        })
        .timeout(_timeout);
  }

  Future<void> updateStatus({
    required String id,
    required String status,
  }) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Request ID is required.');
    }
    if (!statuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Invalid request status.');
    }

    await _requests
        .doc(id)
        .update({'status': status, 'updatedAt': FieldValue.serverTimestamp()})
        .timeout(_timeout);
  }

  Future<void> deleteRequest(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Request ID is required.');
    }
    await _requests.doc(id).delete().timeout(_timeout);
  }
}

String maintenanceErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'Request timed out. Check your internet connection.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied. Check your Firestore rules.';
      case 'unavailable':
        return 'Cannot reach the server. Check your internet connection.';
      case 'not-found':
        return 'This maintenance request no longer exists.';
    }
    return error.message ?? 'Firestore error (${error.code}).';
  }
  if (error is ArgumentError || error is FormatException) {
    return error.toString();
  }
  return 'Could not save or load maintenance requests. Please try again.';
}
