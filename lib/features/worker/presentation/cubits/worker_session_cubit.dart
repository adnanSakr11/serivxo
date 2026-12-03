import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/config/app_config.dart';

class WorkerSessionState extends Equatable {
  final bool loading;
  final String name;
  final String? photoUrl;
  final String craft;
  final String about;
  final String phone;
  final String email;
  final int experienceYears;
  final List<String> portfolio;
  final double ratingSum;
  final int ratingCount;
  final bool isAvailable;
  final String? error;

  const WorkerSessionState({
    this.loading = true,
    this.name = '',
    this.photoUrl,
    this.craft = '',
    this.about = '',
    this.phone = '',
    this.email = '',
    this.experienceYears = 0,
    this.portfolio = const [],
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.isAvailable = true,
    this.error,
  });

  double? get averageRating =>
      ratingCount == 0 ? null : ratingSum / ratingCount;

  String get firstName {
    final first = name.trim().split(' ').first;
    return first.isEmpty ? 'there' : first;
  }

  // `error` is intentionally not carried over: any new state clears it.
  WorkerSessionState copyWith({
    bool? loading,
    bool? isAvailable,
    String? error,
  }) =>
      WorkerSessionState(
        loading: loading ?? this.loading,
        name: name,
        photoUrl: photoUrl,
        craft: craft,
        about: about,
        phone: phone,
        email: email,
        experienceYears: experienceYears,
        portfolio: portfolio,
        ratingSum: ratingSum,
        ratingCount: ratingCount,
        isAvailable: isAvailable ?? this.isAvailable,
        error: error,
      );

  @override
  List<Object?> get props => [
        loading, name, photoUrl, craft, about, phone, email, experienceYears,
        portfolio, ratingSum, ratingCount, isAvailable, error,
      ];
}

/// Streams the logged-in worker's own document, so every worker tab (home,
/// profile...) stays in sync, and owns the availability switch.
class WorkerSessionCubit extends Cubit<WorkerSessionState> {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  WorkerSessionCubit({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _db = firestore,
        super(const WorkerSessionState());

  DocumentReference<Map<String, dynamic>>? get _ref {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db.collection(AppConfig.workersCollection).doc(uid);
  }

  void start() {
    final ref = _ref;
    if (ref == null) return;
    _sub?.cancel();
    _sub = ref.snapshots().listen(
      (snap) {
        final d = snap.data() ?? {};
        final user = _auth.currentUser;
        final photo = (d[AppConfig.fieldPhoto] as String?) ?? user?.photoURL;
        emit(WorkerSessionState(
          loading: false,
          name: (d[AppConfig.fieldName] as String?) ??
              user?.displayName ??
              'Worker',
          photoUrl: (photo == null || photo.isEmpty) ? null : photo,
          craft: (d[AppConfig.fieldCraft] as String?) ?? '',
          about: (d[AppConfig.fieldAbout] as String?) ?? '',
          phone: (d[AppConfig.fieldPhone] as String?) ?? '',
          email: (d[AppConfig.fieldEmail] as String?) ?? user?.email ?? '',
          experienceYears:
              (d[AppConfig.fieldExperience] as num?)?.toInt() ?? 0,
          portfolio: (d[AppConfig.fieldPortfolio] as List?)
                  ?.whereType<String>()
                  .toList() ??
              const [],
          ratingSum: (d[AppConfig.fieldRatingSum] as num?)?.toDouble() ?? 0,
          ratingCount: (d[AppConfig.fieldRatingCount] as num?)?.toInt() ?? 0,
          // Missing field = available (old accounts).
          isAvailable: d[AppConfig.fieldIsAvailable] != false,
        ));
      },
      onError: (_) => emit(
        state.copyWith(loading: false, error: 'Could not load your profile.'),
      ),
    );
  }

  Future<void> setAvailable(bool value) async {
    final ref = _ref;
    if (ref == null) return;
    try {
      await ref.update({
        AppConfig.fieldIsAvailable: value,
        AppConfig.fieldUpdatedAt: FieldValue.serverTimestamp(),
      });
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          error: 'Could not change your availability. Try again.',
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