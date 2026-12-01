import 'package:dartz/dartz.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/assistant_reply.dart';
import '../../domain/entities/customer_context.dart';
import '../../domain/entities/worker_summary.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../datasources/assistant_remote_datasource.dart';
import '../datasources/customer_remote_datasource.dart';
import '../datasources/workers_remote_datasource.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  final AssistantRemoteDataSource _assistant;
  final WorkersRemoteDataSource _workers;
  final CustomerRemoteDataSource _customer;

  AssistantRepositoryImpl({
    required AssistantRemoteDataSource assistant,
    required WorkersRemoteDataSource workers,
    required CustomerRemoteDataSource customer,
  })  : _assistant = assistant,
        _workers = workers,
        _customer = customer;

  @override
  Future<Either<Failure, AssistantReply>> ask(String message) =>
      _guard(() => _assistant.send(message));

  @override
    @override
  Future<Either<Failure, List<WorkerSummary>>> fetchWorkers({
    String? craft,
    required String governorate,
  }) =>
      _guard(() => _workers.fetch(craft: craft, governorate: governorate));

  @override
  Future<Either<Failure, CustomerContext>> getCustomerContext() =>
      _guard(_customer.getContext);

  @override
  Future<Either<Failure, void>> saveGovernorate(String governorate) =>
      _guard<void>(() => _customer.saveGovernorate(governorate));

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      final value = await run();
      return Right(value);
    } on RateLimitException {
      return const Left(RateLimitFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      AppLogger.w('Server exception', e.message);
      return const Left(ServerFailure());
    } on FirebaseException catch (e) {
      AppLogger.w('Firebase exception', '${e.code}: ${e.message}');
      if (e.code == 'unavailable') return const Left(NetworkFailure());
      if (e.code == 'permission-denied') return const Left(PermissionFailure());
      // 'failed-precondition' = a Firestore index is missing (see debug log)
      return const Left(ServerFailure());
    } catch (e, st) {
      AppLogger.e('Assistant repository error', e, st);
      return Left(UnknownFailure(e.toString()));
    }
  }
}
