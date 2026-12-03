import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/config/app_config.dart';
import '../../domain/entities/worker_summary.dart';

class WorkersRemoteDataSource {
  final FirebaseFirestore _db;
  WorkersRemoteDataSource(this._db);

  /// Workers with a finished profile, of [craft], who serve [governorate].
  /// Ranking by distance/score happens in FindWorkersUseCase.
  Future<List<WorkerSummary>> fetch({
    String? craft,
    required String governorate,
  }) async {
    var query = _db
        .collection(AppConfig.workersCollection)
        .where(AppConfig.fieldAreas, arrayContains: governorate)
        .where(AppConfig.fieldProfileComplete, isEqualTo: true);
    if (craft != null) {
      query = query.where(AppConfig.fieldCraft, isEqualTo: craft);
    }
    final snap = await query.limit(50).get();
    return snap.docs.map((d) => _fromDoc(d.id, d.data())).toList();
  }

  WorkerSummary _fromDoc(String uid, Map<String, dynamic> data) {
    final loc = data[AppConfig.fieldLocation];
    return WorkerSummary(
      uid: uid,
      name: (data[AppConfig.fieldName] as String?) ?? 'Worker',
      phone: (data[AppConfig.fieldPhone] as String?) ?? '',
      photoUrl: data[AppConfig.fieldPhoto] as String?,
      craft: (data[AppConfig.fieldCraft] as String?) ?? '',
      experienceYears: (data[AppConfig.fieldExperience] as num?)?.toInt() ?? 0,
      about: (data[AppConfig.fieldAbout] as String?) ?? '',
      portfolio: (data[AppConfig.fieldPortfolio] as List?)
              ?.whereType<String>()
              .toList() ??
          const [],
      lat: loc is GeoPoint ? loc.latitude : null,
      lng: loc is GeoPoint ? loc.longitude : null,
      isOnline: data[AppConfig.fieldIsOnline] == true,
      ratingSum: (data[AppConfig.fieldRatingSum] as num?)?.toDouble() ?? 0,
      ratingCount: (data[AppConfig.fieldRatingCount] as num?)?.toInt() ?? 0,
      isAvailable: data[AppConfig.fieldIsAvailable] != false,
    );
  }
}