import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../../assistant/domain/usecases/assistant_usecases.dart';

class HomeState extends Equatable {
  final bool ready;
  final bool loadingWorkers;
  final bool workersFailed;
  final String? governorate;
  final double? lat;
  final double? lng;
  final WorkersSearchResult? result;
  final String? error;

  const HomeState({
    this.ready = false,
    this.loadingWorkers = false,
    this.workersFailed = false,
    this.governorate,
    this.lat,
    this.lng,
    this.result,
    this.error,
  });

  String? get suggestedGovernorate =>
      (lat != null && lng != null) ? nearestGovernorate(lat!, lng!) : null;

  // `error` is intentionally not carried over: any new state clears it.
  HomeState copyWith({
    bool? ready,
    bool? loadingWorkers,
    bool? workersFailed,
    String? governorate,
    double? lat,
    double? lng,
    WorkersSearchResult? result,
    String? error,
  }) =>
      HomeState(
        ready: ready ?? this.ready,
        loadingWorkers: loadingWorkers ?? this.loadingWorkers,
        workersFailed: workersFailed ?? this.workersFailed,
        governorate: governorate ?? this.governorate,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        result: result ?? this.result,
        error: error,
      );

  @override
  List<Object?> get props => [
        ready, loadingWorkers, workersFailed, governorate,
        lat, lng, result, error,
      ];
}

class HomeCubit extends Cubit<HomeState> {
  final GetCustomerContextUseCase _getContext;
  final SaveGovernorateUseCase _saveGovernorate;
  final FindWorkersUseCase _findWorkers;

  HomeCubit({
    required GetCustomerContextUseCase getContextUseCase,
    required SaveGovernorateUseCase saveGovernorateUseCase,
    required FindWorkersUseCase findWorkersUseCase,
  })  : _getContext = getContextUseCase,
        _saveGovernorate = saveGovernorateUseCase,
        _findWorkers = findWorkersUseCase,
        super(const HomeState());

  /// [silent] keeps the current list on screen while refreshing.
  Future<void> load({bool silent = false}) async {
    final result = await _getContext();
    if (isClosed) return;
    await result.fold(
      (failure) async =>
          emit(state.copyWith(ready: true, error: failure.message)),
      (c) async {
        emit(state.copyWith(
          ready: true,
          governorate: c.governorate,
          lat: c.lat,
          lng: c.lng,
        ));
        if (state.governorate != null) await _loadWorkers(silent: silent);
      },
    );
  }

  Future<void> setGovernorate(String governorate) async {
    if (governorate == state.governorate) return;
    emit(state.copyWith(governorate: governorate));
    final saved = await _saveGovernorate(governorate);
    if (isClosed) return;
    saved.fold((f) => emit(state.copyWith(error: f.message)), (_) {});
    await _loadWorkers();
  }

  Future<void> _loadWorkers({bool silent = false}) async {
    final governorate = state.governorate;
    if (governorate == null) return;
    emit(state.copyWith(
      loadingWorkers: !silent || state.result == null,
      workersFailed: false,
    ));
    final res = await _findWorkers(
      governorate: governorate,
      lat: state.lat,
      lng: state.lng,
    );
    if (isClosed) return;
    res.fold(
      (_) => emit(state.copyWith(loadingWorkers: false, workersFailed: true)),
      (r) => emit(state.copyWith(loadingWorkers: false, result: r)),
    );
  }
}