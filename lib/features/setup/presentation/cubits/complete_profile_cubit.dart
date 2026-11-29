import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servixo/core/config/app_config.dart';
import 'package:servixo/core/error/exceptions.dart';
import 'package:servixo/core/navigation/account_resolver.dart';
import 'package:servixo/features/auth/domain/entities/app_user.dart';
import 'package:servixo/features/setup/data/image_upload_service.dart';

class CompleteProfileState extends Equatable {
  final bool loading;
  final bool hasBasics; // عامل سجل بالإيميل (الاسم والرقم موجودين)
  final UserRole role;
  final String? craft;
  final Set<String> areas;
  final List<Uint8List> portfolio;
  final bool busy;
  final bool completed;
  final String? error;

  const CompleteProfileState({
    this.loading = true,
    this.hasBasics = false,
    this.role = UserRole.customer,
    this.craft,
    this.areas = const {},
    this.portfolio = const [],
    this.busy = false,
    this.completed = false,
    this.error,
  });

  // `error` بيتمسح مع أي state جديدة
  CompleteProfileState copyWith({
    bool? loading,
    bool? hasBasics,
    UserRole? role,
    String? craft,
    Set<String>? areas,
    List<Uint8List>? portfolio,
    bool? busy,
    bool? completed,
    String? error,
  }) =>
      CompleteProfileState(
        loading: loading ?? this.loading,
        hasBasics: hasBasics ?? this.hasBasics,
        role: role ?? this.role,
        craft: craft ?? this.craft,
        areas: areas ?? this.areas,
        portfolio: portfolio ?? this.portfolio,
        busy: busy ?? this.busy,
        completed: completed ?? this.completed,
        error: error,
      );

  @override
  List<Object?> get props =>
      [loading, hasBasics, role, craft, areas, portfolio, busy, completed, error];
}

class CompleteProfileCubit extends Cubit<CompleteProfileState> {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final ImageUploadService _uploader;
  final ImagePicker _picker = ImagePicker();

  CompleteProfileCubit({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required ImageUploadService uploader,
  })  : _auth = auth,
        _db = firestore,
        _uploader = uploader,
        super(const CompleteProfileState());

  Future<void> init() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final acc = await loadAccount(_db, uid);
    if (isClosed) return;
    final isWorker = acc.type == AccountType.worker;
    emit(state.copyWith(
      loading: false,
      hasBasics: isWorker,
      role: isWorker ? UserRole.provider : state.role,
    ));
  }

  void setRole(UserRole r) => emit(state.copyWith(role: r));
  void setCraft(String c) => emit(state.copyWith(craft: c));

  void toggleArea(String a) {
    final next = {...state.areas};
    next.contains(a) ? next.remove(a) : next.add(a);
    emit(state.copyWith(areas: next));
  }

  Future<void> addPortfolio() async {
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1024,
        imageQuality: 80,
        limit: 8,
      );
      if (files.isEmpty) return;
      final bytes = await Future.wait(files.map((f) => f.readAsBytes()));
      emit(state.copyWith(portfolio: [...state.portfolio, ...bytes].take(8).toList()));
    } catch (_) {
      emit(state.copyWith(error: 'Could not open the gallery.'));
    }
  }

  void removePortfolio(int i) {
    final next = [...state.portfolio]..removeAt(i);
    emit(state.copyWith(portfolio: next));
  }

  Future<void> submit({
    required String phone,
    String about = '',
    int years = 0,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final isWorker = state.role == UserRole.provider;
    if (isWorker && state.craft == null) {
      emit(state.copyWith(error: 'Choose your craft'));
      return;
    }
    if (isWorker && state.areas.isEmpty) {
      emit(state.copyWith(error: 'Choose at least one area you serve'));
      return;
    }

    emit(state.copyWith(busy: true));
    try {
      final acc = await loadAccount(_db, user.uid);
      final data = <String, dynamic>{
        AppConfig.fieldRole: state.role.value,
        AppConfig.fieldProfileComplete: true,
      };

      // يوزر جوجل جديد: مفيش document لسه
      if (!acc.exists) {
        data.addAll({
          AppConfig.fieldName: user.displayName ?? user.email?.split('@')[0] ?? 'User',
          AppConfig.fieldEmail: user.email ?? '',
          AppConfig.fieldPhone: phone,
          AppConfig.fieldPhoto: user.photoURL,
          AppConfig.fieldIsOnline: true,
          AppConfig.fieldSetupComplete: false,
          AppConfig.fieldLastSeen: FieldValue.serverTimestamp(),
          AppConfig.fieldCreatedAt: FieldValue.serverTimestamp(),
        });
      }

      if (isWorker) {
        final urls = await Future.wait(state.portfolio.map(_uploader.upload));
        data.addAll({
          AppConfig.fieldCraft: state.craft,
          AppConfig.fieldExperience: years,
          AppConfig.fieldAbout: about,
          AppConfig.fieldAreas: state.areas.toList(),
          AppConfig.fieldPortfolio: urls,
        });
      }

      final col = isWorker ? AppConfig.workersCollection : AppConfig.usersCollection;
      await _db
          .collection(col)
          .doc(user.uid)
          .set(data, SetOptions(merge: true));

      emit(state.copyWith(busy: false, completed: true));
    } on UploadException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Something went wrong. Try again.'));
    }
  }
}