import 'package:flutter/material.dart';

import 'models/maintenance_request.dart';
import 'services/maintenance_service.dart';
import 'registration.dart'; // AuthStore + roles
import 'theme.dart';

// ---------------------------------------------------------------------------
// Shared demo data (in memory)
// ---------------------------------------------------------------------------
// An announcement with a title (tag) so it can be added / edited.
class Announcement {
  String tag;
  String text;
  Announcement(this.tag, this.text);
}

class DemoData {
  static const announcements = [
    'Water interruption this Saturday, 8 AM to 12 NN.',
    'Rent is due every 5th of the month.',
    'Quiet hours start at 10 PM.',
  ];

  // Editable list used by the Announcements screen.
  static final List<Announcement> notices = [
    Announcement('Water advisory', announcements[0]),
    Announcement('Rent reminder', announcements[1]),
    Announcement('Community living', announcements[2]),
  ];
}

// ---------------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------------
IconData _noticeIcon(String tag) {
  final t = tag.toLowerCase();
  if (t.contains('water')) return Icons.water_drop_outlined;
  if (t.contains('rent')) return Icons.event_outlined;
  if (t.contains('community') || t.contains('quiet')) {
    return Icons.nightlight_outlined;
  }
  return Icons.campaign_outlined;
}

String _categoryOf(String issue) {
  final t = issue.toLowerCase();
  if (t.contains('faucet') ||
      t.contains('leak') ||
      t.contains('water') ||
      t.contains('pipe') ||
      t.contains('toilet')) {
    return 'Plumbing';
  }
  if (t.contains('light') ||
      t.contains('electric') ||
      t.contains('outlet') ||
      t.contains('socket')) {
    return 'Electrical';
  }
  return 'General';
}

IconData _categoryIcon(String category) {
  switch (category) {
    case 'Plumbing':
      return Icons.water_drop_outlined;
    case 'Electrical':
      return Icons.bolt_outlined;
    default:
      return Icons.handyman_outlined;
  }
}

PillKind _statusKind(String s) => s == 'Done'
    ? PillKind.good
    : s == 'In progress'
    ? PillKind.neutral
    : PillKind.warn;

Widget _kv(String k, String v) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    children: [
      Text(k, style: const TextStyle(fontSize: 12, color: SH.muted)),
      const Spacer(),
      Text(
        v,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ],
  ),
);

Widget _heading(String left, [String? right]) => Row(
  children: [
    Text(
      left,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
    const Spacer(),
    if (right != null)
      Text(right, style: const TextStyle(fontSize: 10, color: SH.muted)),
  ],
);

// ---------------------------------------------------------------------------
// Tenant: My Room
// ---------------------------------------------------------------------------
class MyRoomPage extends StatelessWidget {
  const MyRoomPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthStore.currentUser!;
    return SHScaffold(
      title: 'My Room',
      subtitle: 'Your own little corner of Selah Haven.',
      navKey: 'myroom',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SHCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const SHIconBox(Icons.king_bed_rounded, size: 56),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Room 2',
                          style: SH.serif(26, weight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        const SHPill('Your room', kind: PillKind.good),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 24, color: SH.line),
                _kv('Tenant', user.name),
                _kv('Monthly rate', '₱3,000'),
                _kv('Due date', 'Every 5th of the month'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SHBalanceCard(),
          const SizedBox(height: 12),
          SHButton(
            label: 'View my payments',
            icon: Icons.account_balance_wallet_outlined,
            soft: true,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyPaymentsPage()),
            ),
          ),
          const SizedBox(height: 12),
          SHCard(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RepairRequestPage()),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.build_outlined, size: 16, color: SH.primary),
                    SizedBox(width: 8),
                    Text(
                      'Something needs attention?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Send a maintenance request so we can help care for your space.',
                  style: TextStyle(fontSize: 11, color: SH.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tenant: My Payments (history)
// ---------------------------------------------------------------------------
class MyPaymentsPage extends StatelessWidget {
  const MyPaymentsPage({super.key});

  static const history = [
    ['September 2026', '₱3,000', 'Paid'],
    ['October 2026', '₱3,000', 'Paid'],
    ['November 2026', '₱3,000', 'Unpaid'],
  ];

  @override
  Widget build(BuildContext context) {
    return SHScaffold(
      title: 'My Payments',
      subtitle: 'Your rent records, clear and simple.',
      navKey: 'payments',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SHBalanceCard(),
          const SizedBox(height: 8),
          const Text(
            'Your current balance is separate from the payment history below.',
            style: TextStyle(fontSize: 10, color: SH.muted),
          ),
          const SizedBox(height: 14),
          _heading('Payment history', 'November 2026'),
          const SizedBox(height: 10),
          for (final item in history)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SHCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        item[2] == 'Paid'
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
                                  size: 20,
                                  color: SH.warnFg,
                                ),
                              ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(item[0], style: SH.cardTitle(15))),
                        Text(
                          item[1],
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
                        const Text(
                          'Rent payment',
                          style: TextStyle(fontSize: 11, color: SH.muted),
                        ),
                        const Spacer(),
                        SHPill(
                          item[2],
                          kind: item[2] == 'Paid'
                              ? PillKind.good
                              : PillKind.warn,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SHBanner(
            icon: Icons.receipt_long_outlined,
            title: 'A record of your rent.',
            subtitle: 'A paid record confirms a previous payment. It does not clear the current balance shown above.',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.help_outline, size: 14, color: SH.muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'For questions about a record, contact your property admin.',
                  style: TextStyle(fontSize: 10, color: SH.muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Everyone: Announcements (admin/staff can add and edit)
// ---------------------------------------------------------------------------
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  // The page needs state (add / edit), so the screen lives in the view.
  @override
  Widget build(BuildContext context) => const _AnnouncementsView();
}

class _AnnouncementsView extends StatefulWidget {
  const _AnnouncementsView();

  @override
  State<_AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<_AnnouncementsView> {
  bool get _canManage => AuthStore.currentUser!.role != UserRole.tenant;

  void _edit([Announcement? a]) {
    final tag = TextEditingController(text: a?.tag ?? '');
    final text = TextEditingController(text: a?.text ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(a == null ? 'Add announcement' : 'Edit announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: tag,
              decoration: SH.deco('Title (e.g. Water advisory)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: text,
              maxLines: 3,
              decoration: SH.deco('Write your announcement'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (text.text.trim().isEmpty) return;
              final title = tag.text.trim().isEmpty
                  ? 'Notice'
                  : tag.text.trim();
              setState(() {
                if (a == null) {
                  DemoData.notices.add(Announcement(title, text.text.trim()));
                } else {
                  a.tag = title;
                  a.text = text.text.trim();
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final manage = _canManage;

    return SHScaffold(
      title: 'Announcements',
      subtitle: manage
          ? 'Keep your community in the know.'
          : 'Good to know, before you go about your day.',
      navKey: manage ? 'more' : 'updates',
      action: manage
          ? IconButton(
              icon: const Icon(Icons.add, color: SH.ink),
              onPressed: () => _edit(),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SHBanner(
            icon: Icons.campaign_outlined,
            title: manage
                ? 'A thoughtful heads-up.'
                : 'A more thoughtful community.',
            subtitle: manage
                ? 'Share reminders and important updates.'
                : 'Updates and reminders from Selah Haven.',
          ),
          const SizedBox(height: 16),
          _heading(
            'Community noticeboard',
            '${DemoData.notices.length} announcements',
          ),
          const SizedBox(height: 10),
          for (final a in DemoData.notices)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SHCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(_noticeIcon(a.tag), size: 14, color: SH.primary),
                        const SizedBox(width: 6),
                        Text(
                          a.tag,
                          style: SH.cardTitle(13).copyWith(color: SH.primary),
                        ),
                        const Spacer(),
                        if (manage)
                          InkWell(
                            onTap: () => _edit(a),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: SH.muted,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(a.text, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
          if (manage) ...[
            const SizedBox(height: 4),
            SHButton(
              label: 'Add announcement',
              icon: Icons.add,
              onPressed: () => _edit(),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text(
                'Announcements are visible to your tenants.',
                style: TextStyle(fontSize: 10, color: SH.muted),
              ),
            ),
          ] else ...[
            const SizedBox(height: 14),
            const Center(
              child: Column(
                children: [
                  Icon(Icons.spa_outlined, size: 16, color: SH.primary),
                  SizedBox(height: 4),
                  Text(
                    'Small reminders. A better place to call home.',
                    style: TextStyle(fontSize: 10, color: SH.muted),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Maintenance: tenants send requests, staff/admin log them and update status
// ---------------------------------------------------------------------------
class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key});

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  final _issue = TextEditingController();
  final _service = MaintenanceService.instance;
  late final Stream<List<MaintenanceRequest>> _requests = _service
      .watchRequests();
  int _filter = 0; // 0 Pending, 1 In progress, 2 Done
  static const _states = MaintenanceService.statuses;

  AppUser get _user => AuthStore.currentUser!;
  bool get _isTenant => _user.role == UserRole.tenant;

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _issue.dispose();
    super.dispose();
  }

  // Used by staff/admin to log a request
  Future<void> _add() async {
    String? error;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(_isTenant ? 'Send request' : 'Log request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _issue,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Describe the issue',
                  border: OutlineInputBorder(),
                ),
              ),
              if (error != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    error!,
                    style: const TextStyle(color: SH.errFg, fontSize: 12),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final issue = _issue.text.trim();
                      if (issue.isEmpty || issue.length > 500) {
                        setDialog(
                          () => error =
                              'Describe the issue using 1 to 500 characters.',
                        );
                        return;
                      }
                      setDialog(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        await _service.addRequest(
                          from: _user.name,
                          issue: issue,
                        );
                        if (!ctx.mounted) return;
                        _issue.clear();
                        Navigator.pop(ctx);
                        _snack('Maintenance request saved');
                      } catch (e) {
                        if (!ctx.mounted) return;
                        setDialog(() {
                          saving = false;
                          error = maintenanceErrorMessage(e);
                        });
                      }
                    },
              child: Text(saving ? 'Saving...' : 'Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SHScaffold(
      title: 'Maintenance',
      subtitle: 'Thoughtful care for every corner.',
      navKey: _isTenant ? 'myroom' : 'more',
      action: _isTenant
          ? null
          : IconButton(
              icon: const Icon(Icons.add, color: SH.ink),
              onPressed: _add,
            ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MaintenanceRequest>>(
              stream: _requests,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        maintenanceErrorMessage(snapshot.error!),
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

                final requests = snapshot.data!;
                final all = _isTenant
                    ? requests.where((r) => r.from == _user.name).toList()
                    : requests;
                final list = all
                    .where((r) => r.status == _states[_filter])
                    .toList();

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    SHBanner(
                      icon: Icons.build_outlined,
                      title: 'Keep your haven in good hands.',
                      subtitle: _isTenant
                          ? 'Track your requests and send new ones.'
                          : 'Review requests and keep tenants updated.',
                    ),
                    const SizedBox(height: 14),
                    SHFilters(
                      options: _states,
                      selected: _filter,
                      onSelected: (i) => setState(() => _filter = i),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      list.length == 1 ? 'Latest request' : 'Requests',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No ${_states[_filter].toLowerCase()} requests',
                          ),
                        ),
                      ),
                    for (final r in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SHCard(
                          padding: const EdgeInsets.all(16),
                          onTap: _isTenant
                              ? null
                              : () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        MaintenanceDetailPage(request: r),
                                  ),
                                ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _categoryIcon(_categoryOf(r.issue)),
                                    size: 15,
                                    color: SH.muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _categoryOf(r.issue),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: SH.muted,
                                    ),
                                  ),
                                  const Spacer(),
                                  SHPill(r.status, kind: _statusKind(r.status)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(r.issue, style: SH.cardTitle(18)),
                              const Divider(height: 22, color: SH.line),
                              Row(
                                children: [
                                  const SHIconBox(
                                    Icons.person_rounded,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Requested by',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: SH.muted,
                                        ),
                                      ),
                                      Text(
                                        r.from,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (!_isTenant) ...[
                                const Divider(height: 22, color: SH.line),
                                const Row(
                                  children: [
                                    Text(
                                      'View request',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: SH.primary,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: SH.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (!_isTenant) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'A little attention. A better stay.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Move a request to In progress when work begins, then mark it Done once the issue is resolved.',
                        style: TextStyle(fontSize: 10, color: SH.muted),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          if (_isTenant)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SHButton(
                label: 'Request a repair',
                icon: Icons.build_outlined,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RepairRequestPage()),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Maintenance request detail (admin / staff): change the status
// ---------------------------------------------------------------------------
class MaintenanceDetailPage extends StatefulWidget {
  const MaintenanceDetailPage({super.key, required this.request});

  final MaintenanceRequest request;

  @override
  State<MaintenanceDetailPage> createState() => _MaintenanceDetailPageState();
}

class _MaintenanceDetailPageState extends State<MaintenanceDetailPage> {
  final _service = MaintenanceService.instance;
  late String _status;
  bool _saving = false;
  String? _error;

  static const _options = [
    ['Pending', 'Awaiting review'],
    ['In progress', 'Repair work has started'],
    ['Done', 'Issue has been resolved'],
  ];

  @override
  void initState() {
    super.initState();
    _status = widget.request.status;
  }

  Future<void> _saveStatus() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.updateStatus(id: widget.request.id, status: _status);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = maintenanceErrorMessage(e);
      });
    }
  }

  Future<void> _deleteRequest() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete request?'),
        content: const Text('This maintenance request will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SH.errFg),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.deleteRequest(widget.request.id);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = maintenanceErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return SHScaffold(
      title: 'Request details',
      subtitle: 'Maintenance · ${roleLabel(AuthStore.currentUser!.role)}',
      navKey: 'more',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SHCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _categoryIcon(_categoryOf(r.issue)),
                      size: 18,
                      color: SH.primary,
                    ),
                    const Spacer(),
                    SHPill(r.status, kind: _statusKind(r.status)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(r.issue, style: SH.cardTitle(22)),
                const Divider(height: 24, color: SH.line),
                Row(
                  children: [
                    const SHIconBox(Icons.person_rounded),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Requested by',
                          style: TextStyle(fontSize: 10, color: SH.muted),
                        ),
                        Text(
                          r.from,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Manage status',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final o in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _saving ? null : () => setState(() => _status = o[0]),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _status == o[0] ? SH.soft : Colors.white,
                    border: Border.all(
                      color: _status == o[0] ? SH.primary : SH.line,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _status == o[0]
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 18,
                        color: _status == o[0] ? SH.primary : SH.muted,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o[0],
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            o[1],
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
            ),
          const SizedBox(height: 8),
          if (_error != null) ...[
            Text(
              _error!,
              style: const TextStyle(color: SH.errFg, fontSize: 12),
            ),
            const SizedBox(height: 8),
          ],
          SHButton(
            label: _saving ? 'Saving...' : 'Save status',
            icon: _saving ? null : Icons.check,
            onPressed: _saving ? null : _saveStatus,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _saving ? null : _deleteRequest,
            icon: const Icon(Icons.delete_outline, color: SH.errFg),
            label: const Text(
              'Delete request',
              style: TextStyle(color: SH.errFg),
            ),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Keep the request status up to date as work progresses.',
              style: TextStyle(fontSize: 10, color: SH.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tenant: "Request a repair" full page
// ---------------------------------------------------------------------------
class RepairRequestPage extends StatefulWidget {
  const RepairRequestPage({super.key});

  @override
  State<RepairRequestPage> createState() => _RepairRequestPageState();
}

class _RepairRequestPageState extends State<RepairRequestPage> {
  final _issue = TextEditingController();
  final _service = MaintenanceService.instance;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _issue.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final issue = _issue.text.trim();
    if (issue.isEmpty || issue.length > 500) {
      setState(() => _error = 'Describe the issue using 1 to 500 characters.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.addRequest(
        from: AuthStore.currentUser!.name,
        issue: issue,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request sent to your admin')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = maintenanceErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthStore.currentUser!;
    return SHScaffold(
      title: 'Request a repair',
      subtitle: 'A little care to keep your stay restful.',
      navKey: 'myroom',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SH.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const SHIconBox(Icons.king_bed_rounded, size: 38),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Room 2', style: SH.cardTitle(14)),
                    Text(
                      user.name,
                      style: const TextStyle(fontSize: 10, color: SH.muted),
                    ),
                  ],
                ),
                const Spacer(),
                const SHPill('Your room', kind: PillKind.good),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SHCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('What needs attention?', style: SH.cardTitle(22)),
                const SizedBox(height: 6),
                const Text(
                  'Describe the issue so we can better understand what needs to be fixed.',
                  style: TextStyle(fontSize: 11, color: SH.muted),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Issue description',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _issue,
                  maxLines: 6,
                  maxLength: 500,
                  decoration: SH.deco(
                    "Tell us what's happening and where the issue is located...",
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: const TextStyle(color: SH.errFg, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 10),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 14, color: SH.muted),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Include the location and any details that may help with the repair.',
                        style: TextStyle(fontSize: 10, color: SH.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SHButton(
                  label: _saving ? 'Sending...' : 'Submit request',
                  icon: _saving ? null : Icons.send_outlined,
                  onPressed: _saving ? null : _submit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Your request will be sent to your property admin.',
              style: TextStyle(fontSize: 10, color: SH.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Admin only: Manage Users
// ---------------------------------------------------------------------------
class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  @override
  Widget build(BuildContext context) {
    final me = AuthStore.currentUser!;
    final users = AuthStore.users;

    return SHScaffold(
      title: 'Manage Users',
      subtitle: 'Everyone who has an account in your haven.',
      navKey: 'more',
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: users.length,
        itemBuilder: (context, i) {
          final u = users[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SHCard(
              child: Row(
                children: [
                  const SHIconBox(Icons.person_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(u.name, style: SH.cardTitle(15)),
                        Text(
                          u.email,
                          style: const TextStyle(fontSize: 11, color: SH.muted),
                        ),
                        const SizedBox(height: 6),
                        SHPill(roleLabel(u.role)),
                      ],
                    ),
                  ),
                  if (u.email != me.email)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: SH.errFg),
                      onPressed: () =>
                          setState(() => AuthStore.remove(u.email)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
