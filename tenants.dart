import 'package:flutter/material.dart';

import 'theme.dart';

class Tenant {
  final String name;
  final String room;
  final String phone;
  const Tenant(this.name, this.room, this.phone);
}

class TenantsPage extends StatelessWidget {
  const TenantsPage({super.key});

  static const tenants = [
    Tenant('Maria Santos', 'Room 1', '0917 000 0001'),
    Tenant('Juan Dela Cruz', 'Room 2', '0917 000 0002'),
    Tenant('Ana Reyes', 'Room 4', '0917 000 0003'),
  ];

  // The page now needs search state, so the screen lives in _TenantsView.
  @override
  Widget build(BuildContext context) => const _TenantsView();
}

class _TenantsView extends StatefulWidget {
  const _TenantsView();

  @override
  State<_TenantsView> createState() => _TenantsViewState();
}

class _TenantsViewState extends State<_TenantsView> {
  String _query = '';

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final list = TenantsPage.tenants
        .where(
          (t) =>
              t.name.toLowerCase().contains(q) ||
              t.room.toLowerCase().contains(q),
        )
        .toList();

    return SHScaffold(
      title: 'Tenants',
      subtitle: 'The people who call Selah Haven home.',
      navKey: 'tenants',
      action: IconButton(
        icon: const Icon(Icons.person_add_alt_outlined, color: SH.ink),
        onPressed: () => _snack('Add tenant coming soon'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SHSearch(
            hint: 'Search by name or room',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Tenant directory',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${TenantsPage.tenants.length} sample profiles',
                style: const TextStyle(fontSize: 10, color: SH.muted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('No tenants found')),
            ),
          for (final tenant in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SHCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SHIconBox(Icons.person_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tenant.name, style: SH.cardTitle(15)),
                              Text(
                                tenant.room,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: SH.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: SH.muted),
                      ],
                    ),
                    const Divider(height: 20, color: SH.line),
                    InkWell(
                      onTap: () => _snack('Calling ${tenant.phone}...'),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 16,
                            color: SH.muted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tenant.phone,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const Spacer(),
                          const Text(
                            'Call',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: SH.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SH.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A little care goes a long way.',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 2),
                Text(
                  'Keep contact details handy for a smoother stay.',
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
