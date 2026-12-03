import 'package:flutter/material.dart';

import 'rooms.dart';
import 'tenants.dart';
import 'payments.dart';
import 'reports.dart' show ReportsPage;
import 'login.dart';
import 'registration.dart'; // AuthStore + roles
import 'role.dart';
import 'theme.dart';

// A menu entry (title, small description, icon, page to open)
class _Tile {
  _Tile(this.label, this.sub, this.icon, this.page);
  final String label;
  final String sub;
  final IconData icon;
  final Widget page;
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  // ---- menu entries: every role uses the rounded icons ----
  List<_Tile> _tilesFor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return [
          _Tile(
            'Rooms',
            'Availability & rates',
            Icons.meeting_room_rounded,
            const RoomsPage(),
          ),
          _Tile(
            'Tenants',
            'People in your haven',
            Icons.groups_rounded,
            const TenantsPage(),
          ),
          _Tile(
            'Payments',
            'Records & collections',
            Icons.payments_rounded,
            const PaymentsPage(),
          ),
          _Tile(
            'Reports',
            'Monthly overview',
            Icons.bar_chart_rounded,
            const ReportsPage(),
          ),
          _Tile(
            'Maintenance',
            'Requests & repairs',
            Icons.handyman_rounded,
            const MaintenancePage(),
          ),
          _Tile(
            'Announcements',
            'Keep everyone informed',
            Icons.campaign_rounded,
            const AnnouncementsPage(),
          ),
        ];
      case UserRole.staff:
        return [
          _Tile(
            'Tenants',
            'People in your haven',
            Icons.groups_rounded,
            const TenantsPage(),
          ),
          _Tile(
            'Payments',
            'Records & collections',
            Icons.payments_rounded,
            const PaymentsPage(),
          ),
          _Tile(
            'Maintenance',
            'Requests & repairs',
            Icons.handyman_rounded,
            const MaintenancePage(),
          ),
          _Tile(
            'Announcements',
            'Keep everyone informed',
            Icons.campaign_rounded,
            const AnnouncementsPage(),
          ),
        ];
      case UserRole.tenant:
        return [
          _Tile(
            'My Room',
            'Room & rent details',
            Icons.king_bed_rounded,
            const MyRoomPage(),
          ),
          _Tile(
            'My Payments',
            'Your payment history',
            Icons.account_balance_wallet_rounded,
            const MyPaymentsPage(),
          ),
          _Tile(
            'Maintenance',
            'Request a repair',
            Icons.handyman_rounded,
            const MaintenancePage(),
          ),
          _Tile(
            'Announcements',
            'Community updates',
            Icons.campaign_rounded,
            const AnnouncementsPage(),
          ),
        ];
    }
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  void _logout(BuildContext context) {
    AuthStore.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  Widget _mini(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: SH.muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  // Green summary card (Total collected / 76% / unpaid / occupancy)
  Widget _summary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SH.soft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total collected',
                      style: TextStyle(fontSize: 11, color: SH.muted),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '₱18,500',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: SH.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Text(
                  '76%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: SH.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _mini('Total unpaid', '₱6,000')),
              Expanded(child: _mini('Occupancy', '7 of 10 rooms')),
            ],
          ),
        ],
      ),
    );
  }

  // The card style used by ALL roles: green background, bold serif title,
  // dark square icon
  Widget _gridCard(BuildContext context, _Tile t) {
    return Material(
      color: SH.soft,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _open(context, t.page),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SHIconBox(t.icon, size: 36),
                  const Spacer(),
                  const Icon(Icons.north_east, size: 16, color: SH.primary),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.label, style: SH.cardTitle(16)),
                  Text(
                    t.sub,
                    style: const TextStyle(fontSize: 10, color: SH.muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, List<_Tile> tiles) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 10) / 2;
        final aspectRatio = (cardWidth / 120).clamp(0.1, 1.45).toDouble();
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: aspectRatio,
          children: [for (final t in tiles) _gridCard(context, t)],
        );
      },
    );
  }

  Widget _adminView(BuildContext context, AppUser user) {
    final tiles = _tilesFor(user.role);
    return SHScaffold(
      title: 'A well-kept haven.',
      subtitle: 'Your property, at a glance · November 2026',
      back: false,
      navKey: 'home',
      action: const Icon(Icons.notifications_none, color: SH.ink),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _summary(),
          const SizedBox(height: 18),
          const Text(
            'Manage your property',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _grid(context, tiles),
          const SizedBox(height: 14),
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roleLabel(user.role),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    user.name,
                    style: const TextStyle(fontSize: 10, color: SH.muted),
                  ),
                ],
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, size: 16, color: SH.primary),
                label: const Text(
                  'Log out',
                  style: TextStyle(fontSize: 12, color: SH.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tenantView(BuildContext context, AppUser user) {
    final tiles = _tilesFor(user.role);
    return SHScaffold(
      title: 'Hello, ${user.name.split(' ').first}.',
      subtitle: 'Settle in. Your haven is right here.',
      back: false,
      navKey: 'home',
      action: const Icon(Icons.notifications_none, color: SH.ink),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SHCard(
            child: Row(
              children: [
                const SHIconBox(Icons.person_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: SH.cardTitle(15)),
                      const Text(
                        'Room 2 · Tenant',
                        style: TextStyle(fontSize: 11, color: SH.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: SH.muted, size: 20),
                  onPressed: () => _logout(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SHBalanceCard(),
          const SizedBox(height: 18),
          const Text(
            'Your stay, made simple',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _grid(context, tiles),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'Easy rent, restful stay.',
              style: TextStyle(fontSize: 11, color: SH.muted),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthStore.currentUser!;
    return user.role == UserRole.tenant
        ? _tenantView(context, user)
        : _adminView(context, user);
  }
}
