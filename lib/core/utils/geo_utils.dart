import 'dart:math' as math;
import '../const/service_data.dart';

/// Great-circle distance between two points, in kilometres (haversine).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(a));
}

/// Name (from [serviceAreas]) of the governorate whose centre is closest.
/// It is only a suggestion: the customer confirms or changes it.
String nearestGovernorate(double lat, double lng) {
  var best = serviceAreas.first;
  var bestDistance = double.infinity;
  governorateCenters.forEach((name, c) {
    final d = distanceKm(lat, lng, c.$1, c.$2);
    if (d < bestDistance) {
      bestDistance = d;
      best = name;
    }
  });
  return best;
}
