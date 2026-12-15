import 'package:flutter/material.dart';

import 'order.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    required this.isAdmin,
  });
  final String orderId;
  final bool isAdmin;

  Widget _info(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  String _num(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: StreamBuilder<TailorOrder?>(
        stream: Store.order(orderId),
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load order',
              subtitle: '${snap.error}',
            );
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final o = snap.data;
          if (o == null) {
            return const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Order not found',
              subtitle: 'It may have been removed.',
            );
          }

          final color = kStatusColor[o.status] ?? kSeed;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Centered(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: cardDeco(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${o.garment} × ${o.quantity}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            StatusChip(status: o.status),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _StepTracker(currentStep: o.step),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: (o.step + 1) / kStatuses.length,
                            minHeight: 6,
                            color: color,
                            backgroundColor: color.withAlpha(30),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Step ${o.step + 1} of ${kStatuses.length} · ${kStatusLabel[o.status]}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (isAdmin)
                    SectionCard(
                      title: 'Update status',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kStatuses
                                .map(
                                  (s) => ChoiceChip(
                                    label: Text(kStatusLabel[s]!),
                                    selected: o.status == s,
                                    onSelected: (_) => Store.setStatus(o.id, s),
                                  ),
                                )
                                .toList(),
                          ),
                          if (o.nextStatus != null) ...[
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: () =>
                                  Store.setStatus(o.id, o.nextStatus!),
                              icon: const Icon(Icons.arrow_forward_rounded),
                              label: Text(
                                'Move to ${kStatusLabel[o.nextStatus]}',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                  if (isAdmin)
                    SectionCard(
                      title: 'Customer',
                      child: Column(
                        children: [
                          _info('Name', o.customerName),
                          _info('Phone', o.phone),
                        ],
                      ),
                    ),

                  SectionCard(
                    title: 'Order info',
                    child: Column(
                      children: [
                        _info('Fabric', o.fabric),
                        _info('Color', o.color),
                        _info('Needed by', fmtDate(o.dueDate)),
                        _info('Placed on', fmtDate(o.createdAt)),
                      ],
                    ),
                  ),

                  SectionCard(
                    title: 'Measurements',
                    child: o.measurements.isEmpty
                        ? const Text(
                            'No measurements given',
                            style: TextStyle(color: Color(0xFF6B7280)),
                          )
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: o.measurements.entries
                                .map(
                                  (e) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kSeed.withAlpha(24),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${cap(e.key)}  ${_num(e.value)} cm',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),

                  SectionCard(
                    title: 'Notes',
                    child: Text(
                      o.notes.isEmpty ? 'No notes' : o.notes,
                      style: TextStyle(
                        color: o.notes.isEmpty ? const Color(0xFF6B7280) : null,
                      ),
                    ),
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

class _StepTracker extends StatelessWidget {
  const _StepTracker({required this.currentStep});
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Row(
      children: List.generate(kStatuses.length * 2 - 1, (i) {
        if (i.isOdd) {
          final done = i ~/ 2 < currentStep;
          return Expanded(
            child: Container(
              height: 3,
              color: done
                  ? kSeed
                  : (dark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
          );
        }
        final idx = i ~/ 2;
        final done = idx <= currentStep;
        final status = kStatuses[idx];
        final color = done
            ? (kStatusColor[status] ?? kSeed)
            : (dark ? const Color(0xFF475569) : const Color(0xFFCBD5E1));
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done
                    ? color
                    : (dark ? const Color(0xFF1E293B) : Colors.white),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: done
                  ? const Icon(Icons.check, size: 13, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 52,
              child: Text(
                kStatusLabel[status] ?? status,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: done
                      ? (dark
                            ? const Color(0xFFF1F5F9)
                            : const Color(0xFF111827))
                      : const Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
