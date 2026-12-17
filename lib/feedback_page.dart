import 'package:flutter/material.dart';

import 'order.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.order});
  final TailorOrder order;

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  int _rating = 5;
  final _comment = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await Store.saveFeedback(
        widget.order.id,
        rating: _rating,
        comment: _comment.text.trim(),
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thank you for your feedback ⭐')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final statusColor = kStatusColor[o.status] ?? kSeed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate your order'),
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
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: statusColor,
                  boxShadow: [
                    BoxShadow(
                      color: statusColor.withAlpha(70),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.rate_review_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.garment} × ${o.quantity}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Order #${o.id} · ${kStatusLabel[o.status]}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'How was your order?',
                child: Column(
                  children: [
                    Text(
                      'Tap a star to rate from 1 to 5',
                      style: TextStyle(
                        fontSize: 12,
                        color: subtextColor(context),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final star = i + 1;
                        final active = star <= _rating;
                        return IconButton(
                          iconSize: 38,
                          onPressed: () => setState(() => _rating = star),
                          icon: Icon(
                            active
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: active ? kGold : const Color(0xFF9CA3AF),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _rating == 5
                          ? 'Excellent ⭐⭐⭐⭐⭐'
                          : _rating == 4
                          ? 'Very good ⭐⭐⭐⭐'
                          : _rating == 3
                          ? 'Good ⭐⭐⭐'
                          : _rating == 2
                          ? 'Fair ⭐⭐'
                          : 'Poor ⭐',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: 'Tell us more',
                child: TextFormField(
                  controller: _comment,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: 'Fit, fabric quality, timing, communication, anything you liked or want improved…',
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _busy ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: statusColor,
                  foregroundColor: Colors.white,
                ),
                icon: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: const Text('Submit feedback'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
