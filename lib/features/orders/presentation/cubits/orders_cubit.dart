import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking_order.dart';
import '../../domain/repo/orders_repository.dart';

class OrdersState extends Equatable {
  final bool loading;
  final List<BookingOrder> orders;
  final String? busyId;
  final String? error;

  const OrdersState({
    this.loading = true,
    this.orders = const [],
    this.busyId,
    this.error,
  });

  // `error` is intentionally not carried over: any new state clears it.
  OrdersState copyWith({
    bool? loading,
    List<BookingOrder>? orders,
    String? busyId,
    bool clearBusy = false,
    String? error,
  }) =>
      OrdersState(
        loading: loading ?? this.loading,
        orders: orders ?? this.orders,
        busyId: clearBusy ? null : (busyId ?? this.busyId),
        error: error,
      );

  @override
  List<Object?> get props => [loading, orders, busyId, error];
}

/// Used by both sides: the customer watches the orders he made, the worker
/// watches the orders sent to him. Firestore streams keep both in sync.
class OrdersCubit extends Cubit<OrdersState> {
  final OrdersRepository _repo;
  final FirebaseAuth _auth;
  StreamSubscription<List<BookingOrder>>? _sub;

  OrdersCubit({required OrdersRepository repo, required FirebaseAuth auth})
      : _repo = repo,
        _auth = auth,
        super(const OrdersState());

  void watch({required bool asWorker}) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    _sub?.cancel();
    final stream =
        asWorker ? _repo.watchForWorker(uid) : _repo.watchForCustomer(uid);
    _sub = stream.listen(
      (orders) => emit(state.copyWith(loading: false, orders: orders)),
      onError: (_) => emit(
        state.copyWith(loading: false, error: 'Could not load orders.'),
      ),
    );
  }

  Future<void> accept(String id) => _set(id, OrderStatus.accepted);

  Future<void> reject(String id, String reason) =>
      _set(id, OrderStatus.rejected, reason: reason);

  Future<void> _set(String id, OrderStatus status, {String? reason}) async {
    emit(state.copyWith(busyId: id));
    try {
      await _repo.setStatus(id, status, reason: reason);
      if (!isClosed) emit(state.copyWith(clearBusy: true));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          clearBusy: true,
          error: 'Could not update the order. Try again.',
        ));
      }
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}