import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'order.dart';

class Store {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  // ---------- auth ----------
  static Future<void> signIn(String email, String pass) =>
      _auth.signInWithEmailAndPassword(email: email, password: pass);

  static Future<void> signUp({
    required String name,
    required String phone,
    required String email,
    required String pass,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'phone': phone,
      'email': email,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> signOut() => _auth.signOut();

  static Stream<Map<String, dynamic>?> profile(String uid) =>
      _db.collection('users').doc(uid).snapshots().map((s) => s.data());

  static Future<void> saveDefaultMeasurements(
    String uid,
    Map<String, double> measurements,
  ) => _db.collection('users').doc(uid).update({
    'defaultMeasurements': measurements,
  });

  // ---------- orders ----------
  static List<TailorOrder> _sorted(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map(TailorOrder.fromDoc).toList();
    final now = DateTime.now();
    list.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
    return list;
  }

  static Stream<List<TailorOrder>> myOrders(String uid) => _db
      .collection('orders')
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map(_sorted);

  static Stream<List<TailorOrder>> allOrders() =>
      _db.collection('orders').snapshots().map(_sorted);

  static Stream<TailorOrder?> order(String id) => _db
      .collection('orders')
      .doc(id)
      .snapshots()
      .map((s) => s.exists ? TailorOrder.fromDoc(s) : null);

  static Future<void> createOrder(Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Not signed in');
    }
    final profileDoc = await _db.collection('users').doc(user.uid).get();
    if (!profileDoc.exists) {
      await _auth.signOut();
      throw StateError('User profile missing — please sign up again');
    }
    await _db.collection('orders').add({
      ...data,
      'userId': user.uid,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> setStatus(String id, String status) =>
      _db.collection('orders').doc(id).update({'status': status});

  static Future<void> cancelOrder(String id) => setStatus(id, 'cancelled');

  static Future<void> saveFeedback(
    String orderId, {
    required int rating,
    required String comment,
  }) => _db.collection('orders').doc(orderId).update({
    'rating': rating,
    'feedback': comment,
    'feedbackAt': FieldValue.serverTimestamp(),
  });

  static Future<void> deleteCustomer(String uid) async {
    final orders = await _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .get();

    final batch = _db.batch();
    for (final doc in orders.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_db.collection('users').doc(uid));
    await batch.commit();
  }
}
