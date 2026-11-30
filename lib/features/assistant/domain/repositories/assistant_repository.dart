import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/assistant_reply.dart';
import '../entities/customer_context.dart';
import '../entities/worker_summary.dart';

abstract class AssistantRepository {
  /// Sends a message in the current conversation with the AI.
  Future<Either<Failure, AssistantReply>> ask(String message);

  /// Workers of [craft] who serve [governorate] (unranked).
  Future<Either<Failure, List<WorkerSummary>>> fetchWorkers({
    required String craft,
    required String governorate,
  });

  Future<Either<Failure, CustomerContext>> getCustomerContext();
  Future<Either<Failure, void>> saveGovernorate(String governorate);
}
