import 'package:flutter/material.dart';

import 'login.dart';
import 'payments.dart';
import 'registration.dart'; // AuthStore + roles
import 'reports.dart' show ReportsPage;
import 'role.dart';
import 'rooms.dart';
import 'tenants.dart';

// ---------------------------------------------------------------------------
// Selah Haven design tokens
// ---------------------------------------------------------------------------
class SH {
  SH._();

  static const primary = Color(0xFF3B6D11);
  static const deep = Color(0xFF244A0D);
  static const bg = Color(0xFFF6F8F0);
  static const soft = Color(0xFFE6F0D8);
  static const field = Color(0xFFF6F8EE);
  static const line = Color(0xFFE3E8D8);
  static const ink = Color(0xFF1F2A14);
  static const muted = Color(0xFF6B7560);
  static const warnBg = Color(0xFFFCEBD2);
  static const warnFg = Color(0xFFB4701A);
  static const errBg = Color(0xFFFCEAE6);
  static const errFg = Color(0xFFC0392B);

  static const headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFA9CF93), Color(0xFFC9E1B8), Color(0xFFDCEBCF)],
  );

  /// Serif style used for titles (falls back to the system serif).
  static TextStyle serif(
    double size, {
    Color color = ink,
    FontWeight weight = FontWeight.w600,
  }) => TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['Times New Roman', 'serif'],
    fontSize: size,
    fontWeight: weight,
    color: color,
  );

  /// Bold serif title used on every card
  static TextStyle cardTitle([double size = 15]) =>
      serif(size, weight: FontWeight.w900);

  /// 3000 -> ₱3,000
  static String peso(int v) =>
      '₱${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

  static OutlineInputBorder _b(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: c),
  );

  static InputDecoration deco(
    String hint, {
    Widget? suffix,
    Widget? prefix,
    String? prefixText,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF9AA392), fontSize: 14),
    suffixIcon: suffix,
    prefixIcon: prefix,
    prefixText: prefixText,
    filled: true,
    fillColor: field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: _b(line),
    enabledBorder: _b(line),
    focusedBorder: _b(primary),
    errorBorder: _b(errFg),
    focusedErrorBorder: _b(errFg),
  );
}

// ---------------------------------------------------------------------------
// Dark green rounded square with a white icon (same as the admin cards)
// ---------------------------------------------------------------------------
class SHIconBox extends StatelessWidget {
  const SHIconBox(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SH.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.55),
    );
  }
}

// ---------------------------------------------------------------------------
// Green gradient header (brand row + role badge + title + subtitle)
// ---------------------------------------------------------------------------
class SHHeader extends StatelessWidget {
  const SHHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.back = true,
    this.action,
  });

  final String title;
  final String subtitle;
  final bool back;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final user = AuthStore.currentUser;
    String badge = '';
    if (user != null) {
      badge = user.role == UserRole.tenant
          ? 'Tenant'
          : user.role == UserRole.staff
          ? 'Staff'
          : 'Admin';
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: SH.headerGradient),
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 10,
        20,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.spa_outlined, size: 16, color: SH.primary),
              const SizedBox(width: 6),
              Text('Selah Haven', style: SH.serif(13)),
              const Spacer(),
              if (badge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      fontSize: 11,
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
              if (back)
                InkWell(
                  onTap: () => Navigator.maybePop(context),
                  child: const Padding(
                    padding: EdgeInsets.only(right: 10),
                    child: Icon(Icons.arrow_back, size: 20, color: SH.ink),
                  ),
                ),
              Expanded(child: Text(title, style: SH.serif(28))),
              ?action,
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: SH.muted)),
        ],
      ),
    );
  }
}

/// Header + body + bottom navigation in one widget.
class SHScaffold extends StatelessWidget {
  const SHScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.back = true,
    this.action,
    this.navKey,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final bool back;
  final Widget? action;

  /// home, rooms, tenants, payments, more, myroom, updates
  final String? navKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SH.bg,
      body: Column(
        children: [
          SHHeader(
            title: title,
            subtitle: subtitle,
            back: back,
            action: action,
          ),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: navKey == null ? null : SHNav(current: navKey!),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom navigation (changes with the role)
// ---------------------------------------------------------------------------
class _NavItem {
  const _NavItem(this.key, this.label, this.icon);
  final String key;
  final String label;
  final IconData icon;
}

class SHNav extends StatelessWidget {
  const SHNav({super.key, required this.current});

  final String current;

  List<_NavItem> _items(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return const [
          _NavItem('home', 'Home', Icons.home_outlined),
          _NavItem('rooms', 'Rooms', Icons.king_bed_outlined),
          _NavItem('tenants', 'Tenants', Icons.groups_outlined),
          _NavItem(
            'payments',
            'Payments',
            Icons.account_balance_wallet_outlined,
          ),
          _NavItem('more', 'More', Icons.menu),
        ];
      case UserRole.staff:
        return const [
          _NavItem('home', 'Home', Icons.home_outlined),
          _NavItem('tenants', 'Tenants', Icons.groups_outlined),
          _NavItem(
            'payments',
            'Payments',
            Icons.account_balance_wallet_outlined,
          ),
          _NavItem('more', 'More', Icons.menu),
        ];
      case UserRole.tenant:
        return const [
          _NavItem('home', 'Home', Icons.home_outlined),
          _NavItem('myroom', 'My room', Icons.king_bed_outlined),
          _NavItem(
            'payments',
            'Payments',
            Icons.account_balance_wallet_outlined,
          ),
          _NavItem('updates', 'Updates', Icons.notifications_none),
        ];
    }
  }

  void _go(BuildContext context, String key, UserRole role) {
    if (key == current) return;
    if (key == 'home') {
      Navigator.popUntil(context, (r) => r.isFirst);
      return;
    }
    final Widget page;
    switch (key) {
      case 'rooms':
        page = const RoomsPage();
        break;
      case 'tenants':
        page = const TenantsPage();
        break;
      case 'payments':
        page = role == UserRole.tenant
            ? const MyPaymentsPage()
            : const PaymentsPage();
        break;
      case 'myroom':
        page = const MyRoomPage();
        break;
      case 'updates':
        page = const AnnouncementsPage();
        break;
      default:
        page = const MorePage();
    }
    final route = MaterialPageRoute(builder: (_) => page);
    if (current == 'home') {
      Navigator.push(context, route);
    } else {
      Navigator.pushReplacement(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = AuthStore.currentUser!.role;
    final items = _items(role);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: SH.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          child: Row(
            children: [
              for (final it in items)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _go(context, it.key, role),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: it.key == current
                                ? SH.soft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            it.icon,
                            size: 20,
                            color: it.key == current ? SH.primary : SH.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          it.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: it.key == current
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: it.key == current ? SH.primary : SH.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small reusable widgets
// ---------------------------------------------------------------------------
class SHCard extends StatelessWidget {
  const SHCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: SH.line),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

enum PillKind { neutral, good, warn }

class SHPill extends StatelessWidget {
  const SHPill(this.text, {super.key, this.kind = PillKind.neutral});

  final String text;
  final PillKind kind;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (kind) {
      case PillKind.good:
        bg = const Color(0xFFDDEBCB);
        fg = SH.primary;
        break;
      case PillKind.warn:
        bg = SH.warnBg;
        fg = SH.warnFg;
        break;
      case PillKind.neutral:
        bg = const Color(0xFFECEFE6);
        fg = SH.muted;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class SHSearch extends StatelessWidget {
  const SHSearch({super.key, required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(26),
      borderSide: BorderSide(color: c),
    );
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: SH.muted, fontSize: 13),
        prefixIcon: const Icon(Icons.search, size: 18, color: SH.muted),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: b(SH.line),
        enabledBorder: b(SH.line),
        focusedBorder: b(SH.primary),
      ),
    );
  }
}

class SHFilters extends StatelessWidget {
  const SHFilters({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < options.length; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == options.length - 1 ? 0 : 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelected(i),
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? SH.primary : Colors.white,
                    border: Border.all(
                      color: i == selected ? SH.primary : SH.line,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    options[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: i == selected ? Colors.white : SH.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SHButton extends StatelessWidget {
  const SHButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.soft = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool soft;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: soft ? SH.soft : SH.primary,
      foregroundColor: soft ? SH.primary : Colors.white,
      minimumSize: const Size.fromHeight(50),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    );
    return icon == null
        ? FilledButton(onPressed: onPressed, style: style, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 18),
            label: Text(label),
          );
  }
}

class SHBanner extends StatelessWidget {
  const SHBanner({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SH.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: SH.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: SH.ink,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 12, color: SH.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label above a rounded input (used on Login + Create account).
/// Bold label, bold typed text, green background.
class SHField extends StatelessWidget {
  const SHField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.validator,
    this.capitalization = TextCapitalization.none,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: SH.ink,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          validator: validator,
          textCapitalization: capitalization,
          // bold typed text
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: SH.ink,
          ),
          decoration: SH
              .deco(hint, suffix: suffix)
              .copyWith(
                // stronger green background
                fillColor: SH.soft,
                hintStyle: const TextStyle(
                  color: SH.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0x663B6D11)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: SH.primary, width: 1.6),
                ),
              ),
        ),
      ],
    );
  }
}

/// Dark green "Current balance" card (tenant screens).
class SHBalanceCard extends StatelessWidget {
  const SHBalanceCard({super.key, this.amount = '₱3,000'});

  final String amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SH.deep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text(
                'Current balance',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Spacer(),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white70,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Rent is due every 5th of the month',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// "More" page (bottom nav) - Reports, Maintenance, Announcements, Users, Logout
// ---------------------------------------------------------------------------
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String sub,
    Widget page,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SHCard(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Row(
          children: [
            SHIconBox(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: SH.cardTitle(15)),
                  Text(
                    sub,
                    style: const TextStyle(fontSize: 11, color: SH.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: SH.muted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthStore.currentUser!;
    final isAdmin = user.role == UserRole.admin;

    return SHScaffold(
      title: 'More',
      subtitle: 'Everything else, in one place.',
      back: false,
      navKey: 'more',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (isAdmin)
            _row(
              context,
              Icons.insights_rounded,
              'Reports',
              'Monthly overview',
              const ReportsPage(),
            ),
          _row(
            context,
            Icons.handyman_rounded,
            'Maintenance',
            'Requests & repairs',
            const MaintenancePage(),
          ),
          _row(
            context,
            Icons.campaign_rounded,
            'Announcements',
            'Keep everyone informed',
            const AnnouncementsPage(),
          ),
          if (isAdmin)
            _row(
              context,
              Icons.manage_accounts_rounded,
              'Manage Users',
              'Accounts & roles',
              const ManageUsersPage(),
            ),
          const SizedBox(height: 8),
          SHButton(
            label: 'Log out',
            icon: Icons.logout,
            soft: true,
            onPressed: () {
              AuthStore.logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (r) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
