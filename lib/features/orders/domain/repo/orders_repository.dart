import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/config/app_config.dart';
import '../entities/booking_order.dart';

class OrdersRepository {
  OrdersRepository(this._db);
  final FirebaseFirestore _db;

  static const ordersCollection = 'orders';
  static const reviewsSubcollection = 'reviews';

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(ordersCollection);

  Future<String> create(BookingOrder o) async {
    final ref = _col.doc();
    await ref.set({
      'customerId': o.customerId,
      'customerName': o.customerName,
      'customerPhone': o.customerPhone,
      'workerId': o.workerId,
      'workerName': o.workerName,
      'workerPhoto': o.workerPhoto,
      'craft': o.craft,
      'title': o.title,
      'description': o.description,
      'address': o.address,
      'date': Timestamp.fromDate(o.date),
      'timeSlot': o.timeSlot,
      'status': OrderStatus.pending.name,
      'rejectionReason': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<BookingOrder>> watchForCustomer(String uid) =>
      _watch('customerId', uid);

  Stream<List<BookingOrder>> watchForWorker(String uid) =>
      _watch('workerId', uid);

  // No orderBy on purpose: sorting here avoids needing a composite index.
  Stream<List<BookingOrder>> _watch(String field, String uid) => _col
          .where(field, isEqualTo: uid)
          .snapshots()
          .map((snap) {
        final list = snap.docs.map(_fromDoc).toList();
        final now = DateTime.now();
        list.sort(
          (a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now),
        );
        return list;
      });

  Future<void> setStatus(String id, OrderStatus status, {String? reason}) =>
      _col.doc(id).update({
        'status': status.name,
        'rejectionReason': reason,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  /// Saves the review, updates the worker's rating totals and completes the
  /// order in one batch (all succeed or none).
  Future<void> submitReview({
    required BookingOrder order,
    required double rating,
    required String comment,
  }) async {
    final workerRef =
        _db.collection(AppConfig.workersCollection).doc(order.workerId);
    final batch = _db.batch();

    // review id = order id, so one order can only have one review
    batch.set(workerRef.collection(reviewsSubcollection).doc(order.id), {
      'customerId': order.customerId,
      'customerName': order.customerName,
      'rating': rating,
      'comment': comment,
      'orderId': order.id,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.update(workerRef, {
      AppConfig.fieldRatingSum: FieldValue.increment(rating),
      AppConfig.fieldRatingCount: FieldValue.increment(1),
    });
    batch.update(_col.doc(order.id), {
      'status': OrderStatus.completed.name,
      'rating': rating,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<List<WorkerReview>> reviews(String workerId) async {
    final snap = await _db
        .collection(AppConfig.workersCollection)
        .doc(workerId)
        .collection(reviewsSubcollection)
        .limit(20)
        .get();
    return snap.docs.map((d) {
      final m = d.data();
      return WorkerReview(
        customerName: (m['customerName'] as String?) ?? 'Customer',
        rating: (m['rating'] as num?)?.toDouble() ?? 0,
        comment: (m['comment'] as String?) ?? '',
      );
    }).toList();
  }

  BookingOrder _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    String s(String k) => (m[k] as String?) ?? '';
    return BookingOrder(
      id: d.id,
      customerId: s('customerId'),
      customerName: s('customerName'),
      customerPhone: s('customerPhone'),
      workerId: s('workerId'),
      workerName: s('workerName'),
      workerPhoto: m['workerPhoto'] as String?,
      craft: s('craft'),
      title: s('title'),
      description: s('description'),
      address: s('address'),
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlot: s('timeSlot'),
      status: OrderStatus.from(m['status'] as String?),
      rejectionReason: m['rejectionReason'] as String?,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      rating: (m['rating'] as num?)?.toDouble(),
    );
  }
}