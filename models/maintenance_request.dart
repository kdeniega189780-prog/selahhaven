import 'package:cloud_firestore/cloud_firestore.dart';

class MaintenanceRequest {
  const MaintenanceRequest({
    required this.id,
    required this.from,
    required this.issue,
    required this.status,
  });

  final String id;
  final String from;
  final String issue;
  final String status;

  factory MaintenanceRequest.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    if (data == null ||
        data['from'] is! String ||
        data['issue'] is! String ||
        data['status'] is! String) {
      throw FormatException(
        'Maintenance request ${doc.id} has invalid fields.',
      );
    }

    return MaintenanceRequest(
      id: doc.id,
      from: data['from'] as String,
      issue: data['issue'] as String,
      status: data['status'] as String,
    );
  }
}
