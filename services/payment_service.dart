import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/payment.dart';

class PaymentService {
  PaymentService._();

  static final PaymentService instance = PaymentService._();
  static const _timeout = Duration(seconds: 10);

  final CollectionReference<Map<String, dynamic>> _payments = FirebaseFirestore
      .instance
      .collection('payments');

  Stream<List<Payment>> watchPayments() {
    return _payments.snapshots().map((snapshot) {
      final payments = snapshot.docs.map(Payment.fromDoc).toList();
      payments.sort((a, b) => b.date.compareTo(a.date));
      return payments;
    });
  }

  Future<void> addPayment({
    required String tenant,
    required int amount,
    required String mode,
  }) async {
    if (tenant.trim().isEmpty) {
      throw ArgumentError.value(tenant, 'tenant', 'Select a tenant.');
    }
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Amount must be positive.');
    }
    if (mode.trim().isEmpty) {
      throw ArgumentError.value(mode, 'mode', 'Select a payment mode.');
    }

    final document = _payments.doc();
    final payment = Payment(
      id: document.id,
      resiboNo: 'RSB-${document.id.substring(0, 8).toUpperCase()}',
      tenant: tenant.trim(),
      amount: amount,
      date: DateTime.now(),
      paid: true,
      mode: mode,
    );

    await document
        .set({...payment.toMap(), 'createdAt': FieldValue.serverTimestamp()})
        .timeout(_timeout);
  }
}

String paymentErrorMessage(Object error) {
  if (error is TimeoutException) {
    return 'Request timed out. Check your internet connection.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Permission denied. Check your Firestore rules.';
      case 'unavailable':
        return 'Cannot reach the server. Check your internet connection.';
    }
    return error.message ?? 'Firestore error (${error.code}).';
  }
  if (error is ArgumentError || error is FormatException) {
    return error.toString();
  }
  return 'Could not save or load payments. Please try again.';
}
