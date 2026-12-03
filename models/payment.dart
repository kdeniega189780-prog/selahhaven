import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  const Payment({
    required this.id,
    required this.resiboNo,
    required this.tenant,
    required this.amount,
    required this.date,
    required this.paid,
    required this.mode,
  });

  final String id;
  final String resiboNo;
  final String tenant;
  final int amount;
  final DateTime date;
  final bool paid;
  final String mode;

  String get dateLabel =>
      '${_months[date.month - 1]} ${date.day}, ${date.year}';

  Map<String, dynamic> toMap() => {
    'resiboNo': resiboNo,
    'tenant': tenant,
    'amount': amount,
    'date': date.toIso8601String(),
    'paid': paid,
    'mode': mode,
  };

  factory Payment.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw FormatException('Payment ${doc.id} has no data.');
    }

    final dateValue = data['date'];
    final date = dateValue is String ? DateTime.tryParse(dateValue) : null;
    final amountValue = data['amount'];
    if (date == null ||
        amountValue is! num ||
        data['resiboNo'] is! String ||
        data['tenant'] is! String ||
        data['paid'] is! bool ||
        data['mode'] is! String) {
      throw FormatException('Payment ${doc.id} has invalid fields.');
    }

    return Payment(
      id: doc.id,
      resiboNo: data['resiboNo'] as String,
      tenant: data['tenant'] as String,
      amount: amountValue.toInt(),
      date: date,
      paid: data['paid'] as bool,
      mode: data['mode'] as String,
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
