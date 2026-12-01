import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/core/navigation/account_resolver.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';
import 'package:servixo/features/setup/presentation/screens/permissions_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/worker/presentation/screens/worker_home_screen.dart';
import '../../features/setup/presentation/screens/complete_profile_screen.dart';

Future<String> resolvePostVerifiedRoute() async {
  final uid = sl<FirebaseAuth>().currentUser?.uid;
  if (uid == null) return LoginScreen.id;
  try {
    final acc = await loadAccount(sl<FirebaseFirestore>(), uid);
    if (!acc.exists || !acc.profileComplete) return CompleteProfileScreen.id;
    if (!acc.setupComplete) return PermissionsScreen.id;
    return acc.type == AccountType.worker ? WorkerHomeScreen.id : HomeScreen.id;
  } catch (_) {
    return HomeScreen.id;
  }
}