class Worker {
  final String id;
  final String name;
  final String? photoUrl;
  final String craft;
  final int experienceYears;
  final bool isOnline;
  final double? rating;
  final int ratingCount;
  final String about;
  final List<String> portfolio;

  const Worker({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.craft,
    this.experienceYears = 0,
    this.isOnline = false,
    this.rating,
    this.ratingCount = 0,
    this.about = '',
    this.portfolio = const [],
  });

  factory Worker.fromMap(String id, Map<String, dynamic> map) {
    return Worker(
      id: id,
      name: (map['name'] ?? '') as String,
      photoUrl: map['photoUrl'] as String?,
      craft: (map['craft'] ?? '') as String,
      experienceYears: (map['experienceYears'] ?? 0) as int,
      isOnline: (map['isOnline'] ?? false) as bool,
      rating: (map['rating'] as num?)?.toDouble(),
      ratingCount: (map['ratingCount'] ?? 0) as int,
      about: (map['about'] ?? '') as String,
      portfolio: List<String>.from(map['portfolio'] ?? const []),
    );
  }
}