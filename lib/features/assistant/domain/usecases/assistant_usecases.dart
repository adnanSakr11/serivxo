import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/geo_utils.dart';
import '../entities/assistant_reply.dart';
import '../entities/customer_context.dart';
import '../entities/worker_summary.dart';
import '../repositories/assistant_repository.dart';

class AskAssistantUseCase {
  final AssistantRepository _repository;
  AskAssistantUseCase(this._repository);

  Future<Either<Failure, AssistantReply>> call(String message) =>
      _repository.ask(message);
}

class GetCustomerContextUseCase {
  final AssistantRepository _repository;
  GetCustomerContextUseCase(this._repository);

  Future<Either<Failure, CustomerContext>> call() =>
      _repository.getCustomerContext();
}

class SaveGovernorateUseCase {
  final AssistantRepository _repository;
  SaveGovernorateUseCase(this._repository);

  Future<Either<Failure, void>> call(String governorate) =>
      _repository.saveGovernorate(governorate);
}

/// Finds the best workers for a craft:
///  1. only workers who serve the customer's governorate (outer limit),
///  2. nearest first, starting with 10 km and widening to 25 then 50 km
///     until somebody is found,
///  3. if nobody is within 50 km, the whole governorate is shown,
///  4. workers with no known location come last.
class FindWorkersUseCase {
  final AssistantRepository _repository;
  FindWorkersUseCase(this._repository);

  static const List<int> radiusBandsKm = [10, 25, 50];

  Future<Either<Failure, WorkersSearchResult>> call({
    required String craft,
    required String governorate,
    double? lat,
    double? lng,
  }) async {
    final result =
        await _repository.fetchWorkers(craft: craft, governorate: governorate);
    return result.map((workers) => _rank(workers, lat, lng));
  }

  WorkersSearchResult _rank(
      List<WorkerSummary> workers, double? lat, double? lng) {
    if (workers.isEmpty) return const WorkersSearchResult([], null);

    final matches = workers.map((w) {
      final known = lat != null && lng != null && w.lat != null && w.lng != null;
      return WorkerMatch(w, known ? distanceKm(lat, lng, w.lat!, w.lng!) : null);
    }).toList();

    final located = matches.where((m) => m.distanceKm != null).toList();
    final unlocated = matches.where((m) => m.distanceKm == null).toList()
      ..sort(_byScoreThenExperience);

    for (final band in radiusBandsKm) {
      final inBand = located.where((m) => m.distanceKm! <= band).toList();
      if (inBand.isNotEmpty) {
        inBand.sort(_byDistance);
        return WorkersSearchResult([...inBand, ...unlocated], band);
      }
    }

    located.sort(_byDistance);
    return WorkersSearchResult([...located, ...unlocated], null);
  }

  // Nearest first; ties (and later, real ratings) break by score, experience.
  int _byDistance(WorkerMatch a, WorkerMatch b) {
    final d = a.distanceKm!.compareTo(b.distanceKm!);
    return d != 0 ? d : _byScoreThenExperience(a, b);
  }

  int _byScoreThenExperience(WorkerMatch a, WorkerMatch b) {
    final s = b.worker.score.compareTo(a.worker.score);
    return s != 0
        ? s
        : b.worker.experienceYears.compareTo(a.worker.experienceYears);
  }
}
