import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servixo/core/config/app_config.dart';
import 'package:servixo/core/error/exceptions.dart';
import 'package:servixo/core/navigation/account_resolver.dart';
import 'package:servixo/features/setup/data/image_upload_service.dart';

class EditProfileState extends Equatable {
  final bool loading;
  final bool isWorker;
  final String initialName;
  final String initialAbout;
  final String? photoUrl; // current saved photo
  final Uint8List? newPhoto; // picked, not uploaded yet
  final List<String> portfolio; // saved portfolio urls
  final List<Uint8List> newPortfolio; // picked, not uploaded yet
  final bool busy;
  final bool completed;
  final String? error;

  const EditProfileState({
    this.loading = true,
    this.isWorker = false,
    this.initialName = '',
    this.initialAbout = '',
    this.photoUrl,
    this.newPhoto,
    this.portfolio = const [],
    this.newPortfolio = const [],
    this.busy = false,
    this.completed = false,
    this.error,
  });

  int get portfolioCount => portfolio.length + newPortfolio.length;

  // `error` is intentionally not carried over: any new state clears it.
  EditProfileState copyWith({
    bool? loading,
    bool? isWorker,
    String? initialName,
    String? initialAbout,
    String? photoUrl,
    Uint8List? newPhoto,
    List<String>? portfolio,
    List<Uint8List>? newPortfolio,
    bool? busy,
    bool? completed,
    String? error,
  }) =>
      EditProfileState(
        loading: loading ?? this.loading,
        isWorker: isWorker ?? this.isWorker,
        initialName: initialName ?? this.initialName,
        initialAbout: initialAbout ?? this.initialAbout,
        photoUrl: photoUrl ?? this.photoUrl,
        newPhoto: newPhoto ?? this.newPhoto,
        portfolio: portfolio ?? this.portfolio,
        newPortfolio: newPortfolio ?? this.newPortfolio,
        busy: busy ?? this.busy,
        completed: completed ?? this.completed,
        error: error,
      );

  @override
  List<Object?> get props => [
        loading, isWorker, initialName, initialAbout, photoUrl, newPhoto,
        portfolio, newPortfolio, busy, completed, error,
      ];
}

/// Edit profile for both customers and workers.
/// Everyone: photo + name. Workers also: about + portfolio.
class EditProfileCubit extends Cubit<EditProfileState> {
  static const int maxPortfolio = 8;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final ImageUploadService _uploader;
  final ImagePicker _picker = ImagePicker();

  EditProfileCubit({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required ImageUploadService uploader,
  })  : _auth = auth,
        _db = firestore,
        _uploader = uploader,
        super(const EditProfileState());

  Future<void> init() async {
    final user = _auth.currentUser;
    if (user == null) {
      emit(state.copyWith(loading: false, error: 'Not signed in.'));
      return;
    }
    try {
      final acc = await loadAccount(_db, user.uid);
      if (isClosed) return;
      final d = acc.data;
      final photo = (d[AppConfig.fieldPhoto] as String?) ?? user.photoURL;
      emit(state.copyWith(
        loading: false,
        isWorker: acc.type == AccountType.worker,
        initialName: (d[AppConfig.fieldName] as String?) ??
            user.displayName ??
            '',
        initialAbout: (d[AppConfig.fieldAbout] as String?) ?? '',
        photoUrl: (photo == null || photo.isEmpty) ? null : photo,
        portfolio: (d[AppConfig.fieldPortfolio] as List?)
                ?.whereType<String>()
                .toList() ??
            const [],
      ));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(loading: false, error: 'Could not load your data.'));
      }
    }
  }

  Future<void> pickPhoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (file == null) return;
      emit(state.copyWith(newPhoto: await file.readAsBytes()));
    } catch (_) {
      emit(state.copyWith(error: 'Could not open the camera or gallery.'));
    }
  }

  Future<void> addPortfolio() async {
    final remaining = maxPortfolio - state.portfolioCount;
    if (remaining <= 0) {
      emit(state.copyWith(error: 'You can add up to $maxPortfolio photos.'));
      return;
    }
    try {
      final files = await _picker.pickMultiImage(
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (files.isEmpty) return;
      final bytes =
          await Future.wait(files.take(remaining).map((f) => f.readAsBytes()));
      emit(state.copyWith(newPortfolio: [...state.newPortfolio, ...bytes]));
    } catch (_) {
      emit(state.copyWith(error: 'Could not open the gallery.'));
    }
  }

  void removeSavedPortfolio(int i) {
    final next = [...state.portfolio]..removeAt(i);
    emit(state.copyWith(portfolio: next));
  }

  void removeNewPortfolio(int i) {
    final next = [...state.newPortfolio]..removeAt(i);
    emit(state.copyWith(newPortfolio: next));
  }

  Future<void> save({required String name, String about = ''}) async {
    final user = _auth.currentUser;
    if (user == null || state.busy) return;
    final cleanName = name.trim();

    emit(state.copyWith(busy: true));
    try {
      final data = <String, dynamic>{
        AppConfig.fieldName: cleanName,
        AppConfig.fieldUpdatedAt: FieldValue.serverTimestamp(),
      };

      if (state.newPhoto != null) {
        final url = await _uploader.upload(state.newPhoto!);
        await user.updatePhotoURL(url);
        data[AppConfig.fieldPhoto] = url;
      }
      if (cleanName != user.displayName) {
        await user.updateDisplayName(cleanName);
      }

      if (state.isWorker) {
        final urls = await Future.wait(state.newPortfolio.map(_uploader.upload));
        data[AppConfig.fieldAbout] = about.trim();
        data[AppConfig.fieldPortfolio] = [...state.portfolio, ...urls];
      }

      // The account lives in either `users` or `workers`.
      final acc = await loadAccount(_db, user.uid);
      if (acc.ref == null) throw StateError('Account document not found');
      await acc.ref!.update(data);

      try {
        await user.reload();
      } catch (_) {}
      if (!isClosed) emit(state.copyWith(busy: false, completed: true));
    } on UploadException catch (e) {
      if (!isClosed) emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(busy: false, error: 'Something went wrong. Try again.'));
      }
    }
  }
}