import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servixo/core/error/exceptions.dart';
import 'package:servixo/features/setup/data/image_upload_service.dart';
import '../../data/tools_repository.dart';

class AddToolState extends Equatable {
  final Uint8List? bytes;
  final bool busy;
  final bool completed;
  final String? error;

  const AddToolState({
    this.bytes,
    this.busy = false,
    this.completed = false,
    this.error,
  });

  // `error` is intentionally not carried over: any new state clears it.
  AddToolState copyWith({
    Uint8List? bytes,
    bool? busy,
    bool? completed,
    String? error,
  }) =>
      AddToolState(
        bytes: bytes ?? this.bytes,
        busy: busy ?? this.busy,
        completed: completed ?? this.completed,
        error: error,
      );

  @override
  List<Object?> get props => [bytes, busy, completed, error];
}

class AddToolCubit extends Cubit<AddToolState> {
  final ToolsRepository _repo;
  final ImageUploadService _uploader;
  final ImagePicker _picker = ImagePicker();

  AddToolCubit({
    required ToolsRepository repo,
    required ImageUploadService uploader,
  })  : _repo = repo,
        _uploader = uploader,
        super(const AddToolState());

  Future<void> pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (file == null) return;
      emit(state.copyWith(bytes: await file.readAsBytes()));
    } catch (_) {
      emit(state.copyWith(error: 'Could not open the camera or gallery.'));
    }
  }

  Future<void> submit({
    required String name,
    required String description,
    required double price,
    required int quantity,
  }) async {
    final bytes = state.bytes;
    if (bytes == null) {
      emit(state.copyWith(error: 'Add a photo of the tool.'));
      return;
    }
    emit(state.copyWith(busy: true));
    try {
      final url = await _uploader.upload(bytes);
      await _repo.addTool(
        name: name,
        description: description,
        imageUrl: url,
        pricePerDay: price,
        quantity: quantity,
      );
      emit(state.copyWith(busy: false, completed: true));
    } on UploadException catch (e) {
      emit(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      emit(state.copyWith(busy: false, error: 'Something went wrong. Try again.'));
    }
  }
}