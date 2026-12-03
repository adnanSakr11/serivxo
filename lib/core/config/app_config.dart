class AppConfig {
  AppConfig._();

  static const String nominatimUserAgent = 'Servixo/1.0';
  static const String imgbbUploadUrl = 'https://api.imgbb.com/1/upload';

  static const String assistantModel = 'gemini-3.5-flash-lite';

  // Collections
  static const String usersCollection = 'users'; // customers only
  static const String workersCollection = 'workers'; // workers only

  // Common fields
  static const String fieldIsOnline = 'isOnline';
  static const String fieldLastSeen = 'lastSeen';
  static const String fieldName = 'name';
  static const String fieldEmail = 'email';
  static const String fieldPhoto = 'photo';
  static const String fieldPhotoUrl = 'photoURL';
  static const String fieldStatus = 'status';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';
  static const String fieldPhone = 'phone';
  static const String fieldRole = 'role';
  static const String fieldSetupComplete = 'setupComplete';
  static const String fieldProfileComplete = 'profileComplete';
  static const String fieldLocation = 'location';
  static const String fieldLocationUpdatedAt = 'locationUpdatedAt';

  // Customer-only fields
  static const String fieldGovernorate = 'governorate';

  // Worker-only fields
  static const String fieldCraft = 'craft';
  static const String fieldExperience = 'experienceYears';
  static const String fieldAbout = 'about';
  static const String fieldAreas = 'serviceAreas';
  static const String fieldPortfolio = 'portfolio';
  static const String fieldRatingSum = 'ratingSum';
  static const String fieldRatingCount = 'ratingCount';
  static const String fieldIsAvailable = 'isAvailable';
}
