import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/customer_context.dart';

class CustomerRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  CustomerRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _db = firestore;

  DocumentReference<Map<String, dynamic>> _doc() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const AuthException(code: 'no-user', message: 'Not signed in');
    }
    return _db.collection(AppConfig.usersCollection).doc(uid);
  }

  Future<CustomerContext> getContext() async {
    final data = (await _doc().get()).data() ?? {};
    final loc = data[AppConfig.fieldLocation];
    return CustomerContext(
      governorate: data[AppConfig.fieldGovernorate] as String?,
      lat: loc is GeoPoint ? loc.latitude : null,
      lng: loc is GeoPoint ? loc.longitude : null,
    );
  }

  Future<void> saveGovernorate(String governorate) =>
      _doc().update({AppConfig.fieldGovernorate: governorate});
}
