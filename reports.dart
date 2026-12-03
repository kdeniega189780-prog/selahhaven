import 'package:flutter/material.dart';

import 'tenants.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Payment model (now with mode of payment + a receipt/resibo number)
// ---------------------------------------------------------------------------
class Payment {
  final String resiboNo;
  final String tenant;
  final int amount;
  final String date;
  final bool paid;
  final String mode; // Cash, GCash, Bank Transfer, Maya
  Payment(
    this.resiboNo,
    this.tenant,
    this.amount,
    this.date,
    this.paid,
    this.mode,
  );
}

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  int _resiboCounter = 1003; // next receipt number after the 3 samples

  final List<Payment> _payments = [
    Payment('RSB-1001', 'Maria Santos', 3000, 'Nov 1, 2026', true, 'GCash'),
    Payment('RSB-1002', 'Juan Dela Cruz', 3000, 'Nov 2, 2026', true, 'Cash'),
    Payment(
      'RSB-1003',
      'Ana Reyes',
      3500,
      'Nov 5, 2026',
      false,
      'Bank Transfer',
    ),
  ];

  int _filter = 0; // 0 All records, 1 Paid, 2 Unpaid

  static const _modes = ['Cash', 'GCash', 'Bank Transfer', 'Maya'];

  // ---- Add payment bottom sheet (now with mode dropdown) ----
  void _openAddSheet() {
    final amount = TextEditingController();
    String? tenant;
    String mode = _modes.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: SH.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add payment',
                          style: SH.serif(24, weight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Record a rent payment for your tenant.',
                          style: TextStyle(fontSize: 12, color: SH.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const Text(
                'Tenant name',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: tenant,
                isExpanded: true,
                decoration: SH.deco('Select tenant'),
                hint: const Text('Select tenant'),
                items: [
                  for (final t in TenantsPage.tenants)
                    DropdownMenuItem(value: t.name, child: Text(t.name)),
                ],
                onChanged: (v) => setSheet(() => tenant = v),
              ),
              const SizedBox(height: 14),

              const Text(
                'Amount',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: SH.deco('0.00', prefixText: '₱  '),
              ),
              const SizedBox(height: 14),

              // ---- Mode of payment dropdown ----
              const Text(
                'Mode of payment',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: mode,
                isExpanded: true,
                decoration: SH.deco('Select mode'),
                items: [
                  for (final m in _modes)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
                onChanged: (v) => setSheet(() => mode = v ?? _modes.first),
              ),

              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: SH.muted),
                  SizedBox(width: 6),
                  Text(
                    'Check the tenant, amount, and mode before saving.',
                    style: TextStyle(fontSize: 11, color: SH.muted),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: SHButton(
                      label: 'Cancel',
                      soft: true,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SHButton(
                      label: 'Save',
                      icon: Icons.check,
                      onPressed: () {
                        final value = int.tryParse(
                          amount.text.replaceAll(',', '').trim(),
                        );
                        if (tenant == null || value == null) return;
                        setState(() {
                          _resiboCounter++;
                          _payments.insert(
                            0,
                            Payment(
                              'RSB-$_resiboCounter',
                              tenant!,
                              value,
                              'Today',
                              true,
                              mode,
                            ),
                          );
                        });
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---- Resibo (receipt) dialog ----
  void _showResibo(Payment p) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.spa_outlined, size: 18, color: SH.primary),
                  const SizedBox(width: 6),
                  Text('Selah Haven', style: SH.serif(14)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Official Resibo',
                style: SH.serif(24, weight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              Text(
                p.resiboNo,
                style: const TextStyle(
                  fontSize: 12,
                  color: SH.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Divider(height: 28, color: SH.line),

              _resiboRow('Received from', p.tenant),
              _resiboRow('Date', p.date),
              _resiboRow('Mode of payment', p.mode),
              _resiboRow('Status', p.paid ? 'Paid' : 'Unpaid'),

              const Divider(height: 28, color: SH.line),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Amount paid',
                    style: TextStyle(fontSize: 13, color: SH.muted),
                  ),
                  Text(
                    SH.peso(p.amount),
                    style: SH.serif(22, weight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              SHButton(
                label: 'Close',
                icon: Icons.check,
                onPressed: () => Navigator.pop(ctx),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Thank you for staying with Selah Haven.',
                  style: TextStyle(fontSize: 10, color: SH.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resiboRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: SH.muted)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final list = _filter == 0
        ? _payments
        : _payments.where((p) => _filter == 1 ? p.paid : !p.paid).toList();

    return SHScaffold(
      title: 'Payments',
      subtitle: 'Keep every rent record in one place.',
      navKey: 'payments',
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Row(
                  children: [
                    Text(
                      'November 2026',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: SH.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SHFilters(
                  options: const ['All records', 'Paid', 'Unpaid'],
                  selected: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Recent payments',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_payments.length} sample records',
                      style: const TextStyle(fontSize: 10, color: SH.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No payments found')),
                  ),
                for (final p in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SHCard(
                      onTap: () => _showResibo(p), // tap card -> open resibo
                      child: Column(
                        children: [
                          Row(
                            children: [
                              p.paid
                                  ? const SHIconBox(Icons.check_rounded)
                                  : Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: SH.warnBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.schedule,
                                        color: SH.warnFg,
                                        size: 20,
                                      ),
                                    ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.tenant, style: SH.cardTitle(15)),
                                    Text(
                                      p.date,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: SH.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                SH.peso(p.amount),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                'Rent payment · ${p.mode}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SH.muted,
                                ),
                              ),
                              const Spacer(),
                              SHPill(
                                p.paid ? 'Paid' : 'Unpaid',
                                kind: p.paid ? PillKind.good : PillKind.warn,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_outlined,
                                size: 12,
                                color: SH.muted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${p.resiboNo} · Tap to view resibo',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: SH.muted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                const Text(
                  'Recent records only. See Reports for monthly totals.',
                  style: TextStyle(fontSize: 10, color: SH.muted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SHButton(
              label: 'Add payment',
              icon: Icons.add,
              onPressed: _openAddSheet,
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  Widget _metric(String label, String value, IconData icon) {
    return SHCard(
      child: Row(
        children: [
          SHIconBox(icon, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: SH.muted),
                ),
                const SizedBox(height: 3),
                Text(value, style: SH.cardTitle(17)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SHScaffold(
      title: 'Reports',
      subtitle: 'A monthly overview of your property.',
      navKey: 'more',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SHBanner(
            icon: Icons.insights_rounded,
            title: 'November 2026',
            subtitle: 'Sample monthly figures',
          ),
          const SizedBox(height: 14),
          _metric('Total collected', '₱18,500', Icons.payments_outlined),
          const SizedBox(height: 10),
          _metric('Total unpaid', '₱6,000', Icons.pending_actions_outlined),
          const SizedBox(height: 10),
          _metric('Occupancy', '7 of 10 rooms', Icons.meeting_room_outlined),
        ],
      ),
    );
  }
}
