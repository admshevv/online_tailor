import 'package:cloud_firestore/cloud_firestore.dart';

const kStatuses = [
  'pending',
  'accepted',
  'cutting',
  'sewing',
  'ready',
  'delivered',
];

class TailorOrder {
  TailorOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.garment,
    required this.fabric,
    required this.color,
    required this.notes,
    required this.status,
    required this.quantity,
    required this.measurements,
    this.dueDate,
    this.createdAt,
    this.rating,
    this.feedback,
  });

  final String id, userId, customerName, phone, garment, fabric, color, notes;
  final String status;
  final int quantity;
  final Map<String, double> measurements;
  final DateTime? dueDate, createdAt;
  final int? rating;
  final String? feedback;

  int get step => kStatuses.indexOf(status);

  bool get isCancelled => status == 'cancelled';
  bool get isDelivered => status == 'delivered';
  bool get canCustomerCancel => status == 'pending' || status == 'accepted';

  String? get nextStatus {
    if (isCancelled || isDelivered) return null;
    final i = step;
    if (i < 0 || i >= kStatuses.length - 1) return null;
    return kStatuses[i + 1];
  }

  factory TailorOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    String s(String k) => (m[k] ?? '').toString();
    DateTime? ts(dynamic v) => v is Timestamp ? v.toDate() : null;

    final meas = <String, double>{};
    final raw = m['measurements'];
    if (raw is Map) {
      raw.forEach((k, v) {
        if (v is num) meas[k.toString()] = v.toDouble();
      });
    }

    return TailorOrder(
      id: d.id,
      userId: s('userId'),
      customerName: s('customerName'),
      phone: s('phone'),
      garment: s('garment'),
      fabric: s('fabric'),
      color: s('color'),
      notes: s('notes'),
      status: s('status').isEmpty ? 'pending' : s('status'),
      quantity: (m['quantity'] as num?)?.toInt() ?? 1,
      measurements: meas,
      dueDate: ts(m['dueDate']),
      createdAt: ts(m['createdAt']),
      rating: (m['rating'] as num?)?.toInt(),
      feedback: m['feedback']?.toString(),
    );
  }
}
