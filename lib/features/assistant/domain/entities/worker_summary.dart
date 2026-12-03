import 'package:equatable/equatable.dart';

class WorkerSummary extends Equatable {
  final String uid;
  final String name;
  final String phone;
  final String? photoUrl;
  final String craft;
  final int experienceYears;
  final String about;
  final List<String> portfolio;
  final double? lat;
  final double? lng;
  final bool isOnline;
  final double ratingSum;
  final int ratingCount;
  final bool isAvailable;

  const WorkerSummary({
    required this.uid,
    required this.name,
    required this.craft,
    required this.isAvailable,
    this.phone = '',
    this.photoUrl,
    this.experienceYears = 0,
    this.about = '',
    this.portfolio = const [],
    this.lat,
    this.lng,
    this.isOnline = false,
    this.ratingSum = 0,
    this.ratingCount = 0,
  });

  /// Average rating, or null while the worker has no reviews.
  double? get averageRating =>
      ratingCount == 0 ? null : ratingSum / ratingCount;

  /// Bayesian score: a new worker starts at 4.0 and moves with real reviews,
  /// so one 5-star review can't outrank 50 reviews averaging 4.8.
  double get score => (4.0 * 5 + ratingSum) / (5 + ratingCount);

  @override
  List<Object?> get props => [
    uid,
    name,
    phone,
    photoUrl,
    craft,
    experienceYears,
    about,
    portfolio,
    lat,
    lng,
    isOnline,
    ratingSum,
    ratingCount,
    isAvailable
  ];
}

class WorkerMatch extends Equatable {
  final WorkerSummary worker;

  /// Null when the customer's or the worker's location is unknown.
  final double? distanceKm;
  const WorkerMatch(this.worker, this.distanceKm);

  @override
  List<Object?> get props => [worker, distanceKm];
}

class WorkersSearchResult extends Equatable {
  final List<WorkerMatch> matches;
  final int? radiusKm;
  const WorkersSearchResult(this.matches, this.radiusKm);

  bool get isEmpty => matches.isEmpty;
  bool get hasDistances => matches.any((m) => m.distanceKm != null);

  @override
  List<Object?> get props => [matches, radiusKm];
}
