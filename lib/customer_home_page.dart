import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'feedback_page.dart';
import 'main.dart';
import 'new_order_page.dart';
import 'order.dart';
import 'order_details_page.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key, required this.profile});
  final Map<String, dynamic>? profile;

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _tab = 0;

  void _goToOrders() => setState(() => _tab = 1);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || widget.profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final uid = user.uid;
    final name = (widget.profile?['name'] ?? 'there').toString();

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            _HomeTab(
              uid: uid,
              name: name,
              profile: widget.profile,
              onTrackOrders: _goToOrders,
            ),
            _OrdersTab(
              uid: uid,
              profile: widget.profile,
              onBack: () => setState(() => _tab = 0),
            ),
            _ProfileTab(uid: uid, profile: widget.profile),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'My orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// HOME TAB
// ============================================================================
class _HomeTab extends StatelessWidget {
  const _HomeTab({
    required this.uid,
    required this.name,
    required this.profile,
    required this.onTrackOrders,
  });
  final String uid;
  final String name;
  final Map<String, dynamic>? profile;
  final VoidCallback onTrackOrders;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Centered(
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.myOrders(uid),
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
          final orders = snap.data!;
          final active = orders
              .where((o) => o.status != 'delivered' && o.status != 'cancelled')
              .length;
          final delivered = orders.where((o) => o.status == 'delivered').length;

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
              _Banner(name: name),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Active',
                      value: '$active',
                      icon: Icons.local_laundry_service_rounded,
                      bg: const Color(0xFF1D4ED8),
                      fg: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatTile(
                      label: 'Delivered',
                      value: '$delivered',
                      icon: Icons.check_circle_rounded,
                      bg: const Color(0xFF15803D),
                      fg: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Quick actions',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.add_circle_outline_rounded,
                      label: 'New order',
                      subtitle: 'Start a tailoring request',
                      bg: kSeed,
                      fg: Colors.white,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewOrderPage(profile: profile),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.local_shipping_outlined,
                      label: 'Track orders',
                      subtitle: 'Follow live status',
                      bg: const Color(0xFFB45309),
                      fg: Colors.white,
                      onTap: onTrackOrders,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'What we can tailor for you',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'From everyday shirts to custom suits & traditional wear',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 12),
              const _ServicesGrid(),
              const SizedBox(height: 28),
              const Text(
                'The Online Tailor promise',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const _HowItWorks(),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================================
// MY ORDERS TAB
// ============================================================================
class _OrdersTab extends StatefulWidget {
  const _OrdersTab({
    required this.uid,
    required this.profile,
    required this.onBack,
  });
  final String uid;
  final Map<String, dynamic>? profile;
  final VoidCallback onBack;

  @override
  State<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<_OrdersTab> {
  String _filter = 'all';
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Centered(
      child: StreamBuilder<List<TailorOrder>>(
        stream: Store.myOrders(widget.uid),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = snap.data!;
          int c(String s) => orders.where((o) => o.status == s).length;

          final list = orders.where((o) {
            final okStatus = _filter == 'all' || o.status == _filter;
            final hay = '${o.garment} ${o.fabric} ${o.color}'.toLowerCase();
            return okStatus && (_q.isEmpty || hay.contains(_q));
          }).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Back to Home',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const Expanded(
                    child: Text(
                      'My orders',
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
                  hintText: 'Search garment, fabric, color…',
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
                                ? 'All (${orders.length})'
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
                EmptyState(
                  icon: Icons.receipt_long_rounded,
                  title: orders.isEmpty
                      ? 'Nothing here yet'
                      : 'No matching orders',
                  subtitle: orders.isEmpty
                      ? 'Orders you place will show up here.'
                      : 'Try clearing the search or filter.',
                )
              else
                ...list.map(
                  (o) => OrderCard(
                    order: o,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            OrderDetailsPage(orderId: o.id, isAdmin: false),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// ============================================================================
// PROFILE TAB (2 cards: My measurements & Feedback)
// ============================================================================
class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.uid, required this.profile});
  final String uid;
  final Map<String, dynamic>? profile;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final name = (profile?['name'] ?? 'Unnamed').toString();
    final email = (profile?['email'] ?? '').toString();
    final phone = (profile?['phone'] ?? '').toString();

    return Centered(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Profile',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: dark ? 'Light mode' : 'Dark mode',
                onPressed: () {
                  themeNotifier.value = dark ? ThemeMode.light : ThemeMode.dark;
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
                  radius: 30,
                  backgroundColor: kGold,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Color(0xFF0F4C5C),
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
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
          const SizedBox(height: 28),
          const Text(
            'My account',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ProfileCard(
                  icon: Icons.straighten_rounded,
                  title: 'My measurements',
                  subtitle: 'Default sizes for future orders',
                  bg: const Color(0xFF1D4ED8),
                  fg: Colors.white,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _MyMeasurementsPage(profile: profile),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _ProfileCard(
                  icon: Icons.rate_review_rounded,
                  title: 'Feedback',
                  subtitle: 'Rate your delivered orders',
                  bg: const Color(0xFFB45309),
                  fg: Colors.white,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => _MyFeedbackListPage(uid: uid),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.bg,
    required this.fg,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: bg,
    borderRadius: BorderRadius.circular(18),
    elevation: 5,
    shadowColor: bg.withAlpha(85),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: fg, size: 26),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(
                color: fg,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: fg.withAlpha(210), fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Open',
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 14, color: fg),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

// ============================================================================
// MY MEASUREMENTS PAGE
// ============================================================================
class _MyMeasurementsPage extends StatefulWidget {
  const _MyMeasurementsPage({required this.profile});
  final Map<String, dynamic>? profile;

  @override
  State<_MyMeasurementsPage> createState() => _MyMeasurementsPageState();
}

class _MyMeasurementsPageState extends State<_MyMeasurementsPage> {
  final Map<String, String> _defaults = {
    'Chest': '',
    'Waist': '',
    'Hips': '',
    'Shoulder': '',
    'Sleeve': '',
    'Length': '',
    'Neck': '',
    'Inseam': '',
  };

  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      final saved = widget.profile?['defaultMeasurements'];
      if (saved is Map) {
        saved.forEach((k, v) {
          if (_defaults.containsKey(k.toString())) {
            _defaults[k.toString()] = v.toString();
          }
        });
      }
    }
  }

  Future<void> _saveDefaults() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final meas = <String, double>{};
    _defaults.forEach((k, v) {
      final d = double.tryParse(v.trim());
      if (d != null) meas[k.toLowerCase()] = d;
    });
    await Store.saveDefaultMeasurements(uid, meas);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Default measurements saved ✅')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My measurements'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Centered(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                title: 'My default sizes (cm)',
                child: LayoutBuilder(
                  builder: (context, box) {
                    final w = (box.maxWidth - 12) / 2;
                    final keys = _defaults.keys.toList();
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: keys.map((k) {
                        return SizedBox(
                          width: w,
                          child: TextFormField(
                            initialValue: _defaults[k],
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: k,
                              suffixText: 'cm',
                            ),
                            onChanged: (v) => _defaults[k] = v,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
              FilledButton.icon(
                onPressed: _saveDefaults,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F4C5C),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save default measurements'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MY FEEDBACK ORDERS LIST PAGE
// ============================================================================
class _MyFeedbackListPage extends StatelessWidget {
  const _MyFeedbackListPage({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Centered(
          child: StreamBuilder<List<TailorOrder>>(
            stream: Store.myOrders(uid),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snap.data!;
              final delivered = all
                  .where((o) => o.status == 'delivered')
                  .toList();
              final inProgress = all
                  .where(
                    (o) => o.status != 'delivered' && o.status != 'cancelled',
                  )
                  .toList();

              if (delivered.isEmpty && inProgress.isEmpty) {
                return const EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'No orders yet',
                  subtitle: 'Place an order to rate it once delivered.',
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionHeader(
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF15803D),
                    title: 'Delivered',
                    subtitle: delivered.isEmpty
                        ? 'No delivered orders yet'
                        : '${delivered.length} order${delivered.length == 1 ? '' : 's'} ready to rate',
                  ),
                  const SizedBox(height: 12),
                  if (delivered.isEmpty)
                    const _NoOrdersBox(
                      text: 'Delivered orders will appear here.',
                    )
                  else
                    ...delivered.map(
                      (o) => _FeedbackOrderTile(
                        order: o,
                        enabled: true,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FeedbackPage(order: o),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    icon: Icons.hourglass_bottom_rounded,
                    color: const Color(0xFFB45309),
                    title: 'Yet to be delivered',
                    subtitle: inProgress.isEmpty
                        ? 'No active orders'
                        : '${inProgress.length} order${inProgress.length == 1 ? '' : 's'} still in progress',
                  ),
                  const SizedBox(height: 12),
                  if (inProgress.isEmpty)
                    const _NoOrdersBox(
                      text: 'You will be able to rate these once delivered.',
                    )
                  else
                    ...inProgress.map(
                      (o) => _FeedbackOrderTile(order: o, enabled: false),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: subtextColor(context)),
            ),
          ],
        ),
      ),
    ],
  );
}

class _NoOrdersBox extends StatelessWidget {
  const _NoOrdersBox({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: isDark(context) ? DarkPalette.border : const Color(0xFFE2E8F0),
      ),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 13, color: subtextColor(context)),
    ),
  );
}

class _FeedbackOrderTile extends StatelessWidget {
  const _FeedbackOrderTile({
    required this.order,
    required this.enabled,
    this.onTap,
  });
  final TailorOrder order;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasFeedback = order.rating != null;
    final statusColor = kStatusColor[order.status] ?? kSeed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Opacity(
        opacity: enabled ? 1 : 0.75,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onTap : null,
            child: Ink(
              decoration: cardDeco(context),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: enabled ? statusColor : statusColor.withAlpha(120),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      enabled
                          ? Icons.checkroom_rounded
                          : Icons.hourglass_top_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${order.garment} × ${order.quantity}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          enabled
                              ? (hasFeedback
                                    ? 'Rated ${order.rating}/5 · Tap to edit'
                                    : 'Not rated yet · Tap to rate')
                              : 'Status: ${kStatusLabel[order.status]} · Rate after delivery',
                          style: TextStyle(
                            fontSize: 12,
                            color: enabled && hasFeedback
                                ? kStatusColor['ready']
                                : subtextColor(context),
                            fontWeight: enabled && hasFeedback
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (enabled && hasFeedback)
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
                          size: 18,
                        ),
                      ),
                    )
                  else if (enabled)
                    const Icon(
                      Icons.rate_review_rounded,
                      color: Color(0xFF6B7280),
                    )
                  else
                    StatusChip(status: order.status),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// SHARED CUSTOMER WIDGETS
// ============================================================================
class _Banner extends StatelessWidget {
  const _Banner({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Container(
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
                'Hi, $name 👋',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Order your next outfit and follow every step live.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(color: kGold, shape: BoxShape.circle),
          child: const Icon(
            Icons.content_cut_rounded,
            color: Color(0xFF0F4C5C),
            size: 26,
          ),
        ),
      ],
    ),
  );
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        Icons.checkroom_rounded,
        'Custom Shirts',
        'Perfect fit, collar, cuffs & fabric choice',
        Color(0xFF1E40AF),
      ),
      (
        Icons.dry_cleaning_rounded,
        'Suits & Blazers',
        'Formal, wedding & office tailoring',
        Color(0xFF6D28D9),
      ),
      (
        Icons.woman_2_rounded,
        'Dresses & Abayas',
        'Modern cuts & traditional elegance',
        Color(0xFFBE185D),
      ),
      (
        Icons.style_rounded,
        'Trousers & Jeans',
        'Hemming, tapering & custom length',
        Color(0xFFB45309),
      ),
      (
        Icons.auto_awesome_rounded,
        'Alterations & Repairs',
        'Resize, restyle or fix any garment',
        Color(0xFF15803D),
      ),
      (
        Icons.workspace_premium_rounded,
        'Traditional Wear',
        'Thobe, kaftan & cultural outfits',
        Color(0xFF0F4C5C),
      ),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 620 ? 3 : 2;
        final w = (box.maxWidth - (cols - 1) * 12) / cols;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items.map((s) {
            return SizedBox(
              width: w,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: s.$4.withAlpha(70)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: s.$4,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(s.$1, color: Colors.white, size: 22),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.$2,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      s.$3,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.bg,
    required this.fg,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color bg;
  final Color fg;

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
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(40),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: fg, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: fg.withAlpha(210)),
            ),
          ],
        ),
      ],
    ),
  );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.bg,
    required this.fg,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String subtitle;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: bg,
    borderRadius: BorderRadius.circular(16),
    elevation: 4,
    shadowColor: bg.withAlpha(80),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: fg, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: fg,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11, color: fg.withAlpha(210)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    const steps = [
      (
        Icons.edit_note_rounded,
        '1. Place your order',
        'Pick the garment, fabric, color, and date you need it by.',
      ),
      (
        Icons.straighten_rounded,
        '2. Add measurements',
        'Fill in chest, waist, sleeve, length and any notes.',
      ),
      (
        Icons.local_shipping_rounded,
        '3. Track live status',
        'Follow Pending → Accepted → Cutting → Sewing → Ready → Delivered.',
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: steps.map((s) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F4C5C),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(s.$1, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.$2,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.$3,
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
