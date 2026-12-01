import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/config/app_config.dart';
import '../../../core/error/exceptions.dart';
import '../../../core/navigation/account_resolver.dart';
import '../domain/entities/tool_item.dart';

/// Thrown when someone else rented the units first.
class ToolUnavailableException implements Exception {
  const ToolUnavailableException();
}

class ToolsRepository {
  ToolsRepository(this._db, this._auth);
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static const toolsCollection = 'tools';
  static const rentalsCollection = 'tool_rentals';

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(toolsCollection);

  String? get currentUid => _auth.currentUser?.uid;

  /// Every tool that still has units to rent. Search is done on the client
  /// (Firestore has no "contains" query).
  Future<List<ToolItem>> fetchAvailable() async {
    final snap =
        await _col.where('quantityAvailable', isGreaterThan: 0).limit(100).get();
    final list = snap.docs.map(_fromDoc).toList();
    final now = DateTime.now();
    list.sort((a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now));
    return list;
  }

  Future<({String name, String phone})> _who() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(code: 'no-user', message: 'Not signed in');
    }
    final acc = await loadAccount(_db, user.uid);
    return (
      name: (acc.data[AppConfig.fieldName] as String?) ??
          user.displayName ??
          'User',
      phone: (acc.data[AppConfig.fieldPhone] as String?) ?? '',
    );
  }

  Future<void> addTool({
    required String name,
    required String description,
    required String imageUrl,
    required double pricePerDay,
    required int quantity,
  }) async {
    final uid = currentUid;
    if (uid == null) {
      throw const AuthException(code: 'no-user', message: 'Not signed in');
    }
    final who = await _who();
    await _col.add({
      'ownerId': uid,
      'ownerName': who.name,
      'ownerPhone': who.phone,
      'name': name,
      'nameLower': name.toLowerCase(),
      'description': description,
      'imageUrl': imageUrl,
      'pricePerDay': pricePerDay,
      'quantityAvailable': quantity,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Reserves [quantity] units for [days] days. The stock check and the
  /// decrement happen in one transaction, so two renters can't take the
  /// same unit.
  Future<void> rent({
    required ToolItem tool,
    required int days,
    required int quantity,
  }) async {
    final uid = currentUid;
    if (uid == null) {
      throw const AuthException(code: 'no-user', message: 'Not signed in');
    }
    final who = await _who();
    await _db.runTransaction((tx) async {
      final ref = _col.doc(tool.id);
      final snap = await tx.get(ref);
      final available =
          (snap.data()?['quantityAvailable'] as num?)?.toInt() ?? 0;
      if (!snap.exists || available < quantity) {
        throw const ToolUnavailableException();
      }
      tx.update(ref, {'quantityAvailable': available - quantity});
      tx.set(_db.collection(rentalsCollection).doc(), {
        'toolId': tool.id,
        'toolName': tool.name,
        'toolImage': tool.imageUrl,
        'ownerId': tool.ownerId,
        'ownerName': tool.ownerName,
        'ownerPhone': tool.ownerPhone,
        'renterId': uid,
        'renterName': who.name,
        'renterPhone': who.phone,
        'days': days,
        'quantity': quantity,
        'pricePerDay': tool.pricePerDay,
        'total': tool.pricePerDay * days * quantity,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  ToolItem _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    String s(String k) => (m[k] as String?) ?? '';
    return ToolItem(
      id: d.id,
      ownerId: s('ownerId'),
      ownerName: s('ownerName'),
      ownerPhone: s('ownerPhone'),
      name: s('name'),
      description: s('description'),
      imageUrl: s('imageUrl'),
      pricePerDay: (m['pricePerDay'] as num?)?.toDouble() ?? 0,
      quantityAvailable: (m['quantityAvailable'] as num?)?.toInt() ?? 0,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}