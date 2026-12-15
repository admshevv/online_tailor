import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'order.dart';
import 'theme.dart';

bool isDark(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

BoxDecoration cardDeco(BuildContext context) {
  final dark = isDark(context);
  return BoxDecoration(
    color: dark ? DarkPalette.card : Colors.white,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(
      color: dark ? DarkPalette.border : const Color(0xFFE5E7EB),
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withAlpha(dark ? 45 : 10),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ],
  );
}

String fmtDate(DateTime? d) =>
    d == null ? '—' : DateFormat('d MMM yyyy').format(d);

String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

Color subtextColor(BuildContext context) =>
    isDark(context) ? DarkPalette.subtext : const Color(0xFF6B7280);

class Centered extends StatelessWidget {
  const Centered({super.key, required this.child, this.maxWidth = 760});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 16),
    padding: const EdgeInsets.all(20),
    decoration: cardDeco(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final c = kStatusColor[status] ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withAlpha(36),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kStatusIcon[status], size: 14, color: c),
          const SizedBox(width: 5),
          Text(
            kStatusLabel[status] ?? status,
            style: TextStyle(
              color: c,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kSeed.withAlpha(32),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 38, color: kSeed),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: subtextColor(context)),
          ),
        ],
      ),
    ),
  );
}

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.showCustomer = false,
    this.onAdvance,
  });
  final TailorOrder order;
  final VoidCallback onTap;
  final bool showCustomer;
  final VoidCallback? onAdvance;

  @override
  Widget build(BuildContext context) {
    final sub = [
      order.fabric,
      order.color,
    ].where((e) => e.isNotEmpty).join(' · ');
    final progress = (order.step + 1) / kStatuses.length;
    final statusColor = kStatusColor[order.status] ?? kSeed;
    final subC = subtextColor(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            decoration: cardDeco(context),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F4C5C),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.checkroom_rounded,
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (showCustomer && order.customerName.isNotEmpty)
                            Text(
                              order.customerName,
                              style: const TextStyle(
                                fontSize: 13,
                                color: kSeed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (sub.isNotEmpty)
                            Text(
                              sub,
                              style: TextStyle(fontSize: 12, color: subC),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.event_rounded, size: 14, color: subC),
                              const SizedBox(width: 4),
                              Text(
                                'Due ${fmtDate(order.dueDate)}',
                                style: TextStyle(fontSize: 12, color: subC),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    color: statusColor,
                    backgroundColor: statusColor.withAlpha(36),
                  ),
                ),
                if (onAdvance != null && order.nextStatus != null) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onAdvance,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(
                        'Next: ${kStatusLabel[order.nextStatus]}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: kSeed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
