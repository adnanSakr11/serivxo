import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../../assistant/domain/usecases/assistant_usecases.dart';

class WorkersBrowseState extends Equatable {
  final bool loading;
  final bool failed;
  final String? governorate;
  final WorkersSearchResult? result;

  const WorkersBrowseState({
    this.loading = true,
    this.failed = false,
    this.governorate,
    this.result,
  });

  /// Workers (nearest first) whose craft is in [crafts].
  List<WorkerMatch> matchesFor(Set<String> crafts) =>
      (result?.matches ?? const <WorkerMatch>[])
          .where((m) => crafts.contains(m.worker.craft))
          .toList();

  @override
  List<Object?> get props => [loading, failed, governorate, result];
}

/// Loads every worker of the customer's governorate, ranked by distance.
/// Screens filter by craft locally.
class WorkersBrowseCubit extends Cubit<WorkersBrowseState> {
  final GetCustomerContextUseCase _getContext;
  final FindWorkersUseCase _findWorkers;

  WorkersBrowseCubit({
    required GetCustomerContextUseCase getContextUseCase,
    required FindWorkersUseCase findWorkersUseCase,
  })  : _getContext = getContextUseCase,
        _findWorkers = findWorkersUseCase,
        super(const WorkersBrowseState());

  Future<void> load() async {
    emit(const WorkersBrowseState());
    final ctx = await _getContext();
    if (isClosed) return;
    await ctx.fold(
      (_) async => emit(const WorkersBrowseState(loading: false, failed: true)),
      (c) async {
        final gov = c.governorate;
        if (gov == null) {
          emit(const WorkersBrowseState(loading: false));
          return;
        }
        final res =
            await _findWorkers(governorate: gov, lat: c.lat, lng: c.lng);
        if (isClosed) return;
        res.fold(
          (_) => emit(const WorkersBrowseState(loading: false, failed: true)),
          (r) => emit(
            WorkersBrowseState(loading: false, governorate: gov, result: r),
          ),
        );
      },
    );
  }
}