import 'package:equatable/equatable.dart';

/// Visit windows the customer can choose from (also used to sort the
/// worker's schedule).
const List<String> kTimeSlots = [
  '09:00 AM - 11:00 AM',
  '11:00 AM - 01:00 PM',
  '01:00 PM - 03:00 PM',
  '03:00 PM - 05:00 PM',
  '05:00 PM - 07:00 PM',
];

enum OrderStatus {
  pending,
  accepted,
  rejected,
  completed,
  cancelled;

  static OrderStatus from(String? v) => OrderStatus.values.firstWhere(
        (e) => e.name == v,
        orElse: () => OrderStatus.pending,
      );
}

/// What the customer typed in the booking form (before it becomes an order).
class BookingDraft extends Equatable {
  final String title;
  final String description;
  final String address;
  final DateTime date;
  final String timeSlot;

  const BookingDraft({
    required this.title,
    required this.description,
    required this.address,
    required this.date,
    required this.timeSlot,
  });

  @override
  List<Object?> get props => [title, description, address, date, timeSlot];
}

class BookingOrder extends Equatable {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String workerId;
  final String workerName;
  final String? workerPhoto;
  final String craft;
  final String title;
  final String description;
  final String address;
  final DateTime date;
  final String timeSlot;
  final OrderStatus status;
  final String? rejectionReason;
  final DateTime? createdAt;
  final double? rating; // set once the customer reviews the job

  const BookingOrder({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.workerId,
    required this.workerName,
    this.workerPhoto,
    required this.craft,
    required this.title,
    required this.description,
    required this.address,
    required this.date,
    required this.timeSlot,
    this.status = OrderStatus.pending,
    this.rejectionReason,
    this.createdAt,
    this.rating,
  });

  /// The visit day has arrived (or passed).
  bool get visitPassed {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !date.isAfter(today);
  }

  bool get canRate => status == OrderStatus.accepted && visitPassed;

  bool get canCancel =>
      status == OrderStatus.pending ||
      (status == OrderStatus.accepted && !visitPassed);

  @override
  List<Object?> get props => [
        id, customerId, customerName, customerPhone, workerId, workerName,
        workerPhoto, craft, title, description, address, date, timeSlot,
        status, rejectionReason, createdAt, rating,
      ];
}

class WorkerReview extends Equatable {
  final String customerName;
  final double rating;
  final String comment;
  const WorkerReview({
    required this.customerName,
    required this.rating,
    this.comment = '',
  });

  @override
  List<Object?> get props => [customerName, rating, comment];
}