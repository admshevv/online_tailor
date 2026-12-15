import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class NewOrderPage extends StatefulWidget {
  const NewOrderPage({super.key, required this.profile});
  final Map<String, dynamic>? profile;

  @override
  State<NewOrderPage> createState() => _NewOrderPageState();
}

class _NewOrderPageState extends State<NewOrderPage> {
  static const _garments = [
    'Shirt',
    'Trousers',
    'Suit',
    'Jacket',
    'Dress',
    'Abaya',
    'Thobe',
    'Skirt',
    'Other',
  ];

  // Automatic measurement fields per garment
  static const Map<String, List<String>> _garmentFields = {
    'Shirt': ['Chest', 'Shoulder', 'Sleeve', 'Length', 'Neck', 'Waist'],
    'Trousers': ['Waist', 'Hips', 'Length', 'Inseam', 'Thigh'],
    'Suit': [
      'Chest',
      'Waist',
      'Hips',
      'Shoulder',
      'Sleeve',
      'Length',
      'Neck',
      'Inseam',
    ],
    'Jacket': [
      'Chest',
      'Shoulder',
      'Sleeve',
      'Length',
      'Waist',
      'Hips',
      'Neck',
    ],
    'Dress': ['Chest', 'Waist', 'Hips', 'Shoulder', 'Length', 'Sleeve'],
    'Abaya': ['Chest', 'Waist', 'Hips', 'Shoulder', 'Length', 'Sleeve'],
    'Thobe': ['Chest', 'Waist', 'Shoulder', 'Length', 'Sleeve', 'Neck'],
    'Skirt': ['Waist', 'Hips', 'Length'],
    'Other': ['Chest', 'Waist', 'Hips', 'Length'],
  };

  final _form = GlobalKey<FormState>();
  final _fabric = TextEditingController();
  final _color = TextEditingController();
  final _notes = TextEditingController();
  final Map<String, TextEditingController> _m = {};

  String _garment = _garments.first;
  int _qty = 1;
  DateTime? _due;
  bool _dueMissing = false, _busy = false;

  List<String> get _fields =>
      _garmentFields[_garment] ?? _garmentFields['Other']!;

  TextEditingController _controllerFor(String f) =>
      _m.putIfAbsent(f, () => TextEditingController());

  @override
  void dispose() {
    _fabric.dispose();
    _color.dispose();
    _notes.dispose();
    for (final c in _m.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) {
      setState(() {
        _due = d;
        _dueMissing = false;
      });
    }
  }

  Future<void> _submit() async {
    final ok = _form.currentState!.validate();
    setState(() => _dueMissing = _due == null);
    if (!ok || _due == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    final meas = <String, double>{};
    for (final f in _fields) {
      final c = _m[f];
      if (c == null) continue;
      final v = double.tryParse(c.text.trim());
      if (v != null) meas[f.toLowerCase()] = v;
    }

    setState(() => _busy = true);
    try {
      await Store.createOrder({
        'customerName': (widget.profile?['name'] ?? '').toString(),
        'phone': (widget.profile?['phone'] ?? '').toString(),
        'garment': _garment,
        'fabric': _fabric.text.trim(),
        'color': _color.text.trim(),
        'quantity': _qty,
        'measurements': meas,
        'notes': _notes.text.trim(),
        'dueDate': Timestamp.fromDate(_due!),
      });
      nav.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Order sent to the tailor ✅')),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        messenger.showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final fields = _fields;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Centered(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner
                Container(
                  padding: const EdgeInsets.all(22),
                  margin: const EdgeInsets.only(bottom: 18),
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
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kGold,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.content_cut_rounded,
                          color: Color(0xFF0F4C5C),
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Custom order',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Measurements update automatically based on the garment you pick.',
                              style: TextStyle(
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

                // 1. Garment chips
                SectionCard(
                  title: '1. Garment',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _garments
                            .map(
                              (g) => ChoiceChip(
                                label: Text(g),
                                selected: _garment == g,
                                selectedColor: kSeed,
                                labelStyle: TextStyle(
                                  color: _garment == g
                                      ? Colors.white
                                      : (dark
                                            ? Colors.white70
                                            : const Color(0xFF111827)),
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (_) => setState(() => _garment = g),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F4C5C).withAlpha(24),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF0F4C5C).withAlpha(70),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 18,
                              color: Color(0xFF0F4C5C),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Auto-selected ${fields.length} measurements for $_garment: ${fields.join(', ')}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F4C5C),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Fabric & details
                SectionCard(
                  title: '2. Fabric & details',
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _fabric,
                        decoration: const InputDecoration(
                          labelText: 'Fabric (e.g. cotton, linen, wool)',
                          prefixIcon: Icon(Icons.texture_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _color,
                        decoration: const InputDecoration(
                          labelText: 'Color / pattern',
                          prefixIcon: Icon(Icons.palette_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: dark
                              ? const Color(0xFF0F172A)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: dark
                                ? const Color(0xFF334155)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.layers_outlined,
                              size: 20,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Quantity',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            IconButton.outlined(
                              onPressed: _qty > 1
                                  ? () => setState(() => _qty--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Text(
                                '$_qty',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton.outlined(
                              onPressed: _qty < 20
                                  ? () => setState(() => _qty++)
                                  : null,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Needed by',
                            prefixIcon: const Icon(Icons.event_rounded),
                            errorText: _dueMissing ? 'Pick a date' : null,
                          ),
                          child: Text(
                            _due == null ? 'Select date' : fmtDate(_due),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Auto-updating measurements
                SectionCard(
                  title: '3. Measurements for $_garment (cm)',
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final w = (box.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: fields
                            .map(
                              (f) => SizedBox(
                                width: w,
                                child: TextFormField(
                                  key: ValueKey('${_garment}_$f'),
                                  controller: _controllerFor(f),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: InputDecoration(
                                    labelText: f,
                                    suffixText: 'cm',
                                  ),
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return null;
                                    }
                                    return double.tryParse(v.trim()) == null
                                        ? 'Numbers only'
                                        : null;
                                  },
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ),

                // 4. Notes
                SectionCard(
                  title: '4. Notes for the tailor',
                  child: TextFormField(
                    controller: _notes,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Style, fit preference, buttons, pockets, anything special…',
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F4C5C),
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
                  label: const Text('Send order to tailor'),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
