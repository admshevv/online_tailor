import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'main.dart';
import 'order.dart';
import 'order_details_page.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key, required this.profile});
  final Map<String, dynamic>? profile;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _view = 0;
  Map<String, dynamic>? _selectedCustomer;

  void _openCustomer(Map<String, dynamic> customer) {
    setState(() {
      _selectedCustomer = customer;
      _view = 3;
    });
  }

  void _backToCustomers() {
    setState(() {
      _selectedCustomer = null;
      _view = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _view,
          children: [
            _OverviewTab(
              profile: widget.profile,
              onOpenOrders: () => setState(() => _view = 1),
              onOpenCustomers: () => setState(() => _view = 2),
              onOpenFeedback: () => setState(() => _view = 4),
            ),
            _OrdersView(
              profile: widget.profile,
              onBack: () => setState(() => _view = 0),
            ),
            _CustomersView(
              onBack: () => setState(() => _view = 0),
              onOpenCustomer: _openCustomer,
            ),
            if (_selectedCustomer != null)
              _CustomerDetailView(
                customer: _selectedCustomer!,
                onBack: _backToCustomers,
              )
            else
              const SizedBox.shrink(),
            _FeedbackView(
              onBack: () => setState(() => _view = 0),
              onOpenCustomer: _openCustomer,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// OVERVIEW TAB
// ============================================================================
class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.profile,
    required this.onOpenOrders,
    required this.onOpenCustomers,
    required this.onOpenFeedback,
  });
  final Map<String, dynamic>? profile;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenCustomers;
  final VoidCallback onOpenFeedback;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final adminName = (profile?['name'] ?? 'Tailor')
        .toString()
        .split(' ')
        .first;

    return Centered(
      maxWidth: 1000,
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.allOrders(),
        builder: (context, snap) {
          final all = snap.data ?? [];
          final totalOrders = all.length;
          final newOrders = all.where((o) => o.status == 'pending').length;
          final inProgress = all
              .where(
                (o) =>
                    o.status == 'accepted' ||
                    o.status == 'cutting' ||
                    o.status == 'sewing',
              )
              .length;
          final ready = all.where((o) => o.status == 'ready').length;
          final delivered = all.where((o) => o.status == 'delivered').length;
          final feedbackCount = all.where((o) => o.rating != null).length;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      kAppName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: dark ? 'Light mode' : 'Dark mode',
                    onPressed: () {
                      themeNotifier.value = dark
                          ? ThemeMode.light
                          : ThemeMode.dark;
                    },
                    icon: Icon(
                      dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: Store.signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF0F4C5C),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tailor dashboard',
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Welcome, $adminName',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Manage live orders and your customers in one place.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: kGold,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.content_cut_rounded,
                        color: Color(0xFF0F4C5C),
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Manage',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MainCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'Orders',
                      subtitle: '$totalOrders total orders',
                      badgeText: newOrders > 0
                          ? '$newOrders new'
                          : 'Up to date',
                      badgeColor: newOrders > 0
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF16A34A),
                      bg: const Color(0xFF1D4ED8),
                      fg: Colors.white,
                      onTap: onOpenOrders,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _MainCard(
                      icon: Icons.people_alt_rounded,
                      title: 'Customers',
                      subtitle: 'View registered clients',
                      badgeText: 'Directory',
                      badgeColor: const Color(0xFF0F4C5C),
                      bg: const Color(0xFFF5B301),
                      fg: const Color(0xFF111827),
                      onTap: onOpenCustomers,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Order pipeline',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatColored(
                      'New',
                      newOrders,
                      const Color(0xFFD97706),
                      Icons.fiber_new_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatColored(
                      'In progress',
                      inProgress,
                      const Color(0xFF6D28D9),
                      Icons.content_cut_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatColored(
                      'Ready',
                      ready,
                      const Color(0xFF15803D),
                      Icons.inventory_2_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatColored(
                      'Delivered',
                      delivered,
                      const Color(0xFF475569),
                      Icons.local_shipping_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _FeedbackBar(count: feedbackCount, onTap: onOpenFeedback),
            ],
          );
        },
      ),
    );
  }
}

class _FeedbackBar extends StatelessWidget {
  const _FeedbackBar({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: dark ? DarkPalette.border : const Color(0xFFE2E8F0),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kGold.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.star_rounded, color: kGold, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  count == 0
                      ? 'Customer feedbacks'
                      : 'Customer feedbacks · $count rated',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: subtextColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatColored extends StatelessWidget {
  const _StatColored(this.label, this.value, this.color, this.icon);
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: color.withAlpha(65),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(45),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 10),
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withAlpha(225),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _MainCard extends StatelessWidget {
  const _MainCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
    required this.bg,
    required this.fg,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: bg,
    borderRadius: BorderRadius.circular(20),
    elevation: 6,
    shadowColor: bg.withAlpha(90),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: fg == Colors.white
                        ? Colors.white.withAlpha(40)
                        : Colors.black.withAlpha(30),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: fg, size: 26),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(
                color: fg,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: fg.withAlpha(210), fontSize: 13),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Open $title',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16, color: fg),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

// ============================================================================
// ORDERS VIEW
// ============================================================================
class _OrdersView extends StatefulWidget {
  const _OrdersView({required this.profile, required this.onBack});
  final Map<String, dynamic>? profile;
  final VoidCallback onBack;

  @override
  State<_OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<_OrdersView> {
  String _filter = 'all';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Centered(
      maxWidth: 1000,
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.allOrders(),
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load orders',
              subtitle: '${snap.error}',
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          int c(String s) => all.where((o) => o.status == s).length;

          final list = all.where((o) {
            final okStatus = _filter == 'all' || o.status == _filter;
            final hay = '${o.customerName} ${o.garment} ${o.phone}'
                .toLowerCase();
            return okStatus && (_q.isEmpty || hay.contains(_q));
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back to dashboard',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Expanded(
                    child: Text(
                      'Orders',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: dark ? 'Light mode' : 'Dark mode',
                    onPressed: () {
                      themeNotifier.value = dark
                          ? ThemeMode.light
                          : ThemeMode.dark;
                    },
                    icon: Icon(
                      dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: Store.signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
                decoration: const InputDecoration(
                  hintText: 'Search customer, garment, phone…',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final s in ['all', ...kStatuses])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            s == 'all'
                                ? 'All (${all.length})'
                                : '${kStatusLabel[s]} (${c(s)})',
                          ),
                          selected: _filter == s,
                          selectedColor: kSeed,
                          labelStyle: TextStyle(
                            color: _filter == s
                                ? Colors.white
                                : (dark
                                      ? Colors.white70
                                      : const Color(0xFF111827)),
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) => setState(() => _filter = s),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (list.isEmpty)
                const EmptyState(
                  icon: Icons.inbox_rounded,
                  title: 'No orders here',
                  subtitle:
                      'New orders appear instantly when customers send them.',
                )
              else
                LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth > 860;
                    Widget card(TailorOrder o) => OrderCard(
                      order: o,
                      showCustomer: true,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              OrderDetailsPage(orderId: o.id, isAdmin: true),
                        ),
                      ),
                      onAdvance: o.nextStatus != null
                          ? () => Store.setStatus(o.id, o.nextStatus!)
                          : null,
                    );
                    if (!wide) {
                      return Column(children: list.map(card).toList());
                    }
                    return Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: list
                          .map(
                            (o) => SizedBox(
                              width: (box.maxWidth - 14) / 2,
                              child: card(o),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================================
// CUSTOMERS VIEW
// ============================================================================
class _CustomersView extends StatelessWidget {
  const _CustomersView({required this.onBack, required this.onOpenCustomer});
  final VoidCallback onBack;
  final ValueChanged<Map<String, dynamic>> onOpenCustomer;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Centered(
      maxWidth: 1000,
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.allOrders(),
        builder: (context, ordersSnap) {
          final orders = ordersSnap.data ?? [];

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('role', isEqualTo: 'customer')
                .snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snap.data!.docs;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back to dashboard',
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Customers',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: dark ? 'Light mode' : 'Dark mode',
                        onPressed: () {
                          themeNotifier.value = dark
                              ? ThemeMode.light
                              : ThemeMode.dark;
                        },
                        icon: Icon(
                          dark
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: Store.signOut,
                        icon: const Icon(Icons.logout_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${docs.length} registered · tap a customer to see details',
                    style: TextStyle(
                      color: subtextColor(context),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (docs.isEmpty)
                    const EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'No customers yet',
                      subtitle: 'Customers will appear here when they sign up.',
                    )
                  else
                    ...docs.map((d) {
                      final data = d.data();
                      final uid = d.id;
                      final name = (data['name'] ?? 'Unnamed').toString();
                      final email = (data['email'] ?? '').toString();
                      final phone = (data['phone'] ?? '').toString();

                      final mine = orders
                          .where((o) => o.userId == uid)
                          .toList();
                      final rated = mine
                          .where((o) => o.rating != null)
                          .toList();
                      final hasFeedback = rated.isNotEmpty;
                      final latest = hasFeedback ? rated.first : null;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => onOpenCustomer({...data, 'uid': uid}),
                            child: Ink(
                              decoration: cardDeco(context),
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 24,
                                        backgroundColor: const Color(
                                          0xFF0F4C5C,
                                        ),
                                        child: Text(
                                          name.isNotEmpty
                                              ? name[0].toUpperCase()
                                              : '?',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 18,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16,
                                              ),
                                            ),
                                            if (email.isNotEmpty)
                                              Text(
                                                email,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: subtextColor(context),
                                                ),
                                              ),
                                            if (phone.isNotEmpty)
                                              Text(
                                                phone,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: subtextColor(context),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      if (hasFeedback)
                                        Container(
                                          margin: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: kGold.withAlpha(40),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.star_rounded,
                                                color: kGold,
                                                size: 16,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${rated.length}',
                                                style: const TextStyle(
                                                  color: Color(0xFF8A6A12),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: kSeed.withAlpha(28),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.arrow_forward_ios_rounded,
                                          size: 14,
                                          color: Color(0xFF0F4C5C),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (latest != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: kGold.withAlpha(24),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: kGold.withAlpha(70),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: List.generate(
                                              5,
                                              (i) => Icon(
                                                i < (latest.rating ?? 0)
                                                    ? Icons.star_rounded
                                                    : Icons.star_border_rounded,
                                                color: i < (latest.rating ?? 0)
                                                    ? kGold
                                                    : const Color(0xFF9CA3AF),
                                                size: 16,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              latest.feedback?.isNotEmpty ==
                                                      true
                                                  ? '“${latest.feedback}”'
                                                  : 'Rated ${latest.rating}/5',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================================
// DEDICATED FEEDBACK VIEW
// ============================================================================
class _FeedbackView extends StatefulWidget {
  const _FeedbackView({required this.onBack, required this.onOpenCustomer});
  final VoidCallback onBack;
  final ValueChanged<Map<String, dynamic>> onOpenCustomer;

  @override
  State<_FeedbackView> createState() => _FeedbackViewState();
}

class _FeedbackViewState extends State<_FeedbackView> {
  int? _stars;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Centered(
      maxWidth: 1000,
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.allOrders(),
        builder: (context, snap) {
          final all = snap.data ?? [];
          final rated = all.where((o) => o.rating != null).toList()
            ..sort(
              (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
                a.createdAt ?? DateTime.now(),
              ),
            );
          final avg = rated.isEmpty
              ? 0.0
              : rated.fold<int>(0, (s, o) => s + (o.rating ?? 0)) /
                    rated.length;

          final filtered = rated.where((o) {
            final matchStar = _stars == null || o.rating == _stars;
            final hay = '${o.customerName} ${o.garment} ${o.feedback ?? ''}'
                .toLowerCase();
            final matchQ = _q.isEmpty || hay.contains(_q);
            return matchStar && matchQ;
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back to dashboard',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Expanded(
                    child: Text(
                      'Customer feedbacks',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: dark ? 'Light mode' : 'Dark mode',
                    onPressed: () {
                      themeNotifier.value = dark
                          ? ThemeMode.light
                          : ThemeMode.dark;
                    },
                    icon: Icon(
                      dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: Store.signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                rated.isEmpty
                    ? 'No feedback yet'
                    : '${rated.length} rated order${rated.length == 1 ? '' : 's'} · avg ${avg.toStringAsFixed(1)}★',
                style: TextStyle(color: subtextColor(context), fontSize: 13),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5B301),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF5B301).withAlpha(70),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.rate_review_rounded,
                        color: Color(0xFF111827),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rated.isEmpty
                                ? 'No customer feedback yet'
                                : '${rated.length} rated order${rated.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              color: Color(0xFF111827),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rated.isEmpty
                                ? 'Feedback from delivered orders will appear here'
                                : 'Average rating ${avg.toStringAsFixed(1)} / 5',
                            style: TextStyle(
                              color: const Color(0xFF111827).withAlpha(190),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (rated.isNotEmpty)
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < avg.round()
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: const Color(0xFF111827),
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: cardDeco(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      onChanged: (v) =>
                          setState(() => _q = v.trim().toLowerCase()),
                      decoration: const InputDecoration(
                        hintText: 'Filter by name, garment or comment…',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _StarChip(
                            label: 'All',
                            selected: _stars == null,
                            onTap: () => setState(() => _stars = null),
                          ),
                          const SizedBox(width: 8),
                          for (final s in [5, 4, 3, 2, 1])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _StarChip(
                                label: '$s★',
                                selected: _stars == s,
                                onTap: () => setState(() => _stars = s),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (rated.isEmpty)
                      Text(
                        'No customer feedback yet.',
                        style: TextStyle(
                          color: subtextColor(context),
                          fontSize: 13,
                        ),
                      )
                    else if (filtered.isEmpty)
                      Text(
                        'No feedback matches your filter.',
                        style: TextStyle(
                          color: subtextColor(context),
                          fontSize: 13,
                        ),
                      )
                    else
                      ...filtered.map(
                        (o) => _FeedbackRow(
                          order: o,
                          onTap: () => _openCustomerByOrder(o),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openCustomerByOrder(TailorOrder order) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(order.userId)
        .get();
    final data = doc.data() ?? {};
    widget.onOpenCustomer({
      ...data,
      'uid': order.userId,
      'name': (data['name'] ?? order.customerName).toString(),
      'phone': (data['phone'] ?? order.phone).toString(),
      'email': (data['email'] ?? '').toString(),
    });
  }
}

class _StarChip extends StatelessWidget {
  const _StarChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: label == 'All'
        ? null
        : Icon(
            Icons.star_rounded,
            size: 16,
            color: selected ? Colors.white : kGold,
          ),
    label: Text(label),
    selected: selected,
    selectedColor: kSeed,
    labelStyle: TextStyle(
      color: selected
          ? Colors.white
          : (isDark(context) ? Colors.white70 : const Color(0xFF111827)),
      fontWeight: FontWeight.w600,
    ),
    onSelected: (_) => onTap(),
  );
}

class _FeedbackRow extends StatelessWidget {
  const _FeedbackRow({required this.order, required this.onTap});
  final TailorOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subC = subtextColor(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDark(context)
                  ? const Color(0xFF151515)
                  : const Color(0xFFF8FAFC),
              border: Border.all(
                color: isDark(context)
                    ? DarkPalette.border
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFF0F4C5C),
                  child: Text(
                    order.customerName.isNotEmpty
                        ? order.customerName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.customerName.isEmpty
                                  ? 'Unnamed customer'
                                  : order.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < (order.rating ?? 0)
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: i < (order.rating ?? 0)
                                    ? kGold
                                    : const Color(0xFF9CA3AF),
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${order.garment} × ${order.quantity} · ${kStatusLabel[order.status]}',
                        style: TextStyle(fontSize: 12, color: subC),
                      ),
                      if (order.feedback?.isNotEmpty == true) ...[
                        const SizedBox(height: 6),
                        Text(
                          '“${order.feedback}”',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: subC),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CUSTOMER DETAIL VIEW
// ============================================================================
class _CustomerDetailView extends StatelessWidget {
  const _CustomerDetailView({required this.customer, required this.onBack});
  final Map<String, dynamic> customer;
  final VoidCallback onBack;

  Future<void> _confirmDelete(BuildContext context, String uid) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete customer?'),
        content: const Text(
          'This will remove the customer document and all their orders permanently. They will no longer show up in Customers.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await Store.deleteCustomer(uid);
      if (context.mounted) {
        onBack();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Customer deleted')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final uid = (customer['uid'] ?? '').toString();
    final name = (customer['name'] ?? 'Unnamed').toString();
    final email = (customer['email'] ?? '').toString();
    final phone = (customer['phone'] ?? '').toString();

    return Centered(
      maxWidth: 1000,
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.allOrders(),
        builder: (context, snap) {
          final all = snap.data ?? [];
          final mine = all.where((o) => o.userId == uid).toList();
          final active = mine
              .where((o) => o.status != 'delivered' && o.status != 'cancelled')
              .length;
          final delivered = mine.where((o) => o.status == 'delivered').length;
          final rated = mine.where((o) => o.rating != null).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back to customers',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Expanded(
                    child: Text(
                      'Customer details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: dark ? 'Light mode' : 'Dark mode',
                    onPressed: () {
                      themeNotifier.value = dark
                          ? ThemeMode.light
                          : ThemeMode.dark;
                    },
                    icon: Icon(
                      dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: Store.signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF0F4C5C),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(30),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: kGold,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                          color: Color(0xFF0F4C5C),
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (email.isNotEmpty)
                            Text(
                              email,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          if (phone.isNotEmpty)
                            Text(
                              phone,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, uid),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFDC2626)),
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Delete customer & their orders'),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: 'Total orders',
                      value: '${mine.length}',
                      bg: const Color(0xFF1D4ED8),
                      icon: Icons.receipt_long_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MiniStat(
                      label: 'Active',
                      value: '$active',
                      bg: const Color(0xFFB45309),
                      icon: Icons.local_laundry_service_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MiniStat(
                      label: 'Delivered',
                      value: '$delivered',
                      bg: const Color(0xFF15803D),
                      icon: Icons.check_circle_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.star_rounded, color: kGold, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Customer feedback (${rated.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (rated.isEmpty)
                const EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'No feedback yet',
                  subtitle: 'This customer has not rated any order.',
                )
              else
                ...rated.map((o) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: cardDeco(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${o.garment} × ${o.quantity}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const Spacer(),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < (o.rating ?? 0)
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    color: i < (o.rating ?? 0)
                                        ? kGold
                                        : const Color(0xFF9CA3AF),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            o.feedback?.isNotEmpty == true
                                ? o.feedback!
                                : 'No comment written.',
                            style: TextStyle(
                              fontSize: 13,
                              color: subtextColor(context),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OrderDetailsPage(
                                      orderId: o.id,
                                      isAdmin: true,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.open_in_new_rounded,
                                  size: 16,
                                ),
                                label: const Text('View order'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 16),
              Text(
                'Orders by $name (${mine.length})',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (mine.isEmpty)
                const EmptyState(
                  icon: Icons.inbox_rounded,
                  title: 'No orders yet',
                  subtitle: 'This customer has not placed any orders.',
                )
              else
                ...mine.map(
                  (o) => OrderCard(
                    order: o,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailsPage(orderId: o.id, isAdmin: true),
                      ),
                    ),
                    onAdvance: o.nextStatus != null
                        ? () => Store.setStatus(o.id, o.nextStatus!)
                        : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.bg,
    required this.icon,
  });
  final String label;
  final String value;
  final Color bg;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: bg.withAlpha(60),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.white.withAlpha(210), fontSize: 11),
        ),
      ],
    ),
  );
}
