import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/config/app_config.dart';
import 'package:servixo/core/navigation/account_resolver.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../domain/entities/booking_order.dart';
import '../../domain/repo/orders_repository.dart';

class BookingState extends Equatable {
  final bool busy;
  final bool done;
  final String? error;
  const BookingState({this.busy = false, this.done = false, this.error});

  @override
  List<Object?> get props => [busy, done, error];
}

class BookingCubit extends Cubit<BookingState> {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final OrdersRepository _repo;

  BookingCubit({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required OrdersRepository repo,
  })  : _auth = auth,
        _db = firestore,
        _repo = repo,
        super(const BookingState());

  Future<void> submit({
    required WorkerSummary worker,
    required BookingDraft draft,
  }) async {
    final user = _auth.currentUser;
    if (user == null || state.busy) return;
    emit(const BookingState(busy: true));
    try {
      final acc = await loadAccount(_db, user.uid);
      final order = BookingOrder(
        id: '',
        customerId: user.uid,
        customerName: (acc.data[AppConfig.fieldName] as String?) ??
            user.displayName ??
            'Customer',
        customerPhone: (acc.data[AppConfig.fieldPhone] as String?) ?? '',
        workerId: worker.uid,
        workerName: worker.name,
        workerPhoto: worker.photoUrl,
        craft: worker.craft,
        title: draft.title,
        description: draft.description,
        address: draft.address,
        date: draft.date,
        timeSlot: draft.timeSlot,
      );
      await _repo.create(order).timeout(const Duration(seconds: 15));
      if (!isClosed) emit(const BookingState(done: true));
    } catch (_) {
      if (!isClosed) {
        emit(const BookingState(
          error: 'Could not send your request. Check your connection and try again.',
        ));
      }
    }
  }
}