import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';

enum AccountType { none, customer, worker }

class Account {
  final AccountType type;
  final DocumentReference<Map<String, dynamic>>? ref;
  final Map<String, dynamic> data;
  const Account(this.type, this.ref, this.data);

  bool get exists => type != AccountType.none;
  bool get setupComplete => data[AppConfig.fieldSetupComplete] == true;
  bool get profileComplete =>
      type == AccountType.customer ||
      data[AppConfig.fieldProfileComplete] == true;
}

Future<Account> loadAccount(FirebaseFirestore db, String uid) async {
  final workerRef = db.collection(AppConfig.workersCollection).doc(uid);
  final w = await workerRef.get();
  if (w.exists) return Account(AccountType.worker, workerRef, w.data() ?? {});

  final userRef = db.collection(AppConfig.usersCollection).doc(uid);
  final u = await userRef.get();
  if (u.exists) return Account(AccountType.customer, userRef, u.data() ?? {});

  return const Account(AccountType.none, null, {});
}