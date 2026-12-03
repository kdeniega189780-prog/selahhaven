import 'package:flutter/material.dart';

import 'models/payment.dart';
import 'services/payment_service.dart';
import 'tenants.dart';
import 'theme.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  final _service = PaymentService.instance;
  late final Stream<List<Payment>> _payments = _service.watchPayments();

  int _filter = 0; // 0 All records, 1 Paid, 2 Unpaid

  static const _modes = ['Cash', 'GCash', 'Bank Transfer', 'Maya'];

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ---- Add payment bottom sheet (now with mode dropdown) ----
  Future<void> _openAddSheet() async {
    final amount = TextEditingController();
    String? tenant;
    String mode = _modes.first;
    bool saving = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> save() async {
            final value = int.tryParse(amount.text.replaceAll(',', '').trim());
            if (tenant == null || value == null || value <= 0) {
              setSheet(() {
                error = tenant == null
                    ? 'Select a tenant.'
                    : 'Enter an amount greater than zero.';
              });
              return;
            }

            setSheet(() {
              saving = true;
              error = null;
            });
            try {
              await _service.addPayment(
                tenant: tenant!,
                amount: value,
                mode: mode,
              );
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              _snack('Payment saved');
            } catch (e) {
              if (!ctx.mounted) return;
              setSheet(() {
                saving = false;
                error = paymentErrorMessage(e);
              });
            }
          }

          return Padding(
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
                      onPressed: saving ? null : () => Navigator.pop(ctx),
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

                if (error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    error!,
                    style: const TextStyle(color: SH.errFg, fontSize: 12),
                  ),
                ],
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
                        onPressed: saving ? null : () => Navigator.pop(ctx),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SHButton(
                        label: saving ? 'Saving...' : 'Save',
                        icon: saving ? null : Icons.check,
                        onPressed: saving ? null : save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    amount.dispose();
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
              _resiboRow('Date', p.dateLabel),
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
    return SHScaffold(
      title: 'Payments',
      subtitle: 'Keep every rent record in one place.',
      navKey: 'payments',
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Payment>>(
              stream: _payments,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        paymentErrorMessage(snapshot.error!),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: SH.errFg),
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: SH.primary),
                  );
                }

                final all = snapshot.data!;
                final list = _filter == 0
                    ? all
                    : all
                          .where((p) => _filter == 1 ? p.paid : !p.paid)
                          .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Row(
                      children: [
                        Text(
                          'Payment records',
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
                          '${all.length} records',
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
                          onTap: () =>
                              _showResibo(p), // tap card -> open resibo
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
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.tenant, style: SH.cardTitle(15)),
                                        Text(
                                          p.dateLabel,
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
                                    kind: p.paid
                                        ? PillKind.good
                                        : PillKind.warn,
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
                );
              },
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
