import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hostel_os/core/constants/app_constants.dart';
import 'package:hostel_os/data/models/user_model.dart';
import 'package:hostel_os/domain/entities/user_entity.dart';
import 'package:hostel_os/firebase_options.dart';

// --- Firebase Auth stream ---
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// --- Current logged-in UserEntity ---
final currentUserProvider = FutureProvider<UserEntity?>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;

  // Try Hive cache first
  final box = Hive.box<UserModel>(AppConstants.userBox);
  final cached = box.get(user.uid);
  if (cached != null) return cached.toEntity();

  // Fetch from Firestore
  final doc = await FirebaseFirestore.instance
      .collection(AppConstants.usersCol)
      .doc(user.uid)
      .get();

  if (!doc.exists) return null;

  final model = UserModel.fromFirestore(doc.data()!, doc.id);
  await box.put(user.uid, model);
  return model.toEntity();
});

/// Streams all staff users (manager / accountant / maintenance / leasing
/// executive — everyone except residents) assigned to a given hostel.
final hostelStaffProvider =
    StreamProvider.family<List<UserEntity>, String>((ref, hostelId) {
  if (hostelId.isEmpty) return const Stream.empty();
  return FirebaseFirestore.instance
      .collection(AppConstants.usersCol)
      .where('hostelId', isEqualTo: hostelId)
      .where('role', whereIn: [
        AppConstants.roleManager,
        AppConstants.roleAccountant,
        AppConstants.roleMaintenance,
        AppConstants.roleLeasingExec,
      ])
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => UserModel.fromFirestore(d.data(), d.id).toEntity())
          .toList());
});

// --- Auth Notifier ---
final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserEntity?>(() => AuthNotifier());

class AuthNotifier extends AsyncNotifier<UserEntity?> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  Future<UserEntity?> build() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchUser(user.uid);
  }

  Future<UserEntity?> _fetchUser(String uid) async {
    final box = Hive.box<UserModel>(AppConstants.userBox);
    final cached = box.get(uid);
    if (cached != null) return cached.toEntity();

    final doc =
        await _firestore.collection(AppConstants.usersCol).doc(uid).get();
    if (!doc.exists) return null;

    final model = UserModel.fromFirestore(doc.data()!, doc.id);
    await box.put(uid, model);
    return model.toEntity();
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      final entity = await _fetchUser(cred.user!.uid);

      // Update last login
      await _firestore
          .collection(AppConstants.usersCol)
          .doc(cred.user!.uid)
          .update({'lastLoginAt': FieldValue.serverTimestamp()});

      return entity;
    });
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    String? hostelId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);

      final now = DateTime.now();
      final model = UserModel(
        id: cred.user!.uid,
        email: email,
        fullName: fullName,
        phone: phone,
        role: role,
        hostelId: hostelId,
        permissions: {},
        isActive: true,
        createdAt: now,
      );

      await _firestore
          .collection(AppConstants.usersCol)
          .doc(cred.user!.uid)
          .set(model.toFirestore());

      final box = Hive.box<UserModel>(AppConstants.userBox);
      await box.put(cred.user!.uid, model);

      return model.toEntity();
    });
  }

  Future<void> signOut() async {
    await _auth.signOut();
    final box = Hive.box<UserModel>(AppConstants.userBox);
    await box.clear();
    state = const AsyncData(null);
  }

  /// Creates a new staff/resident account (Manager, Accountant, Maintenance,
  /// Leasing Executive, Resident) on behalf of the currently signed-in Owner,
  /// WITHOUT replacing the Owner's active session.
  ///
  /// Firebase's standard `createUserWithEmailAndPassword` automatically signs
  /// the caller in as the newly created user — which would kick the Owner out
  /// mid-flow. To avoid that, we spin up a short-lived secondary [FirebaseApp]
  /// instance, perform the account creation there, then tear it down. The
  /// Owner's primary app instance (and session) is never touched.
  Future<UserEntity> createStaffUser({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String role,
    required String hostelId,
    Map<String, bool> permissions = const {},
  }) async {
    state = const AsyncLoading();
    late final UserEntity created;
    state = await AsyncValue.guard(() async {
      final secondaryAppName =
          'staffCreation_${DateTime.now().millisecondsSinceEpoch}';
      final secondaryApp = await Firebase.initializeApp(
        name: secondaryAppName,
        options: DefaultFirebaseOptions.currentPlatform,
      );

      try {
        final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
        final cred = await secondaryAuth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final now = DateTime.now();
        final model = UserModel(
          id: cred.user!.uid,
          email: email,
          fullName: fullName,
          phone: phone,
          role: role,
          hostelId: hostelId,
          permissions: permissions,
          isActive: true,
          createdAt: now,
        );

        // Write the new user's profile via the PRIMARY Firestore instance
        // (Firestore access isn't tied to which Auth session is active for
        // writes, only security rules — and the Owner is still authenticated
        // on the primary app, so this write is performed as the Owner).
        await _firestore
            .collection(AppConstants.usersCol)
            .doc(cred.user!.uid)
            .set(model.toFirestore());

        // Sign the secondary instance back out so the new account isn't left
        // dangling in a signed-in state on a stray app instance.
        await secondaryAuth.signOut();

        created = model.toEntity();
      } finally {
        // Always clean up the temporary app, even if creation failed.
        await secondaryApp.delete();
      }

      // Return type for AsyncValue.guard requires returning the *current*
      // user's state, not the newly created one — re-fetch the Owner so the
      // Owner's own provider state stays correct after this operation.
      final ownerUid = FirebaseAuth.instance.currentUser?.uid;
      if (ownerUid == null) return null;
      return _fetchUser(ownerUid);
    });

    return created;
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
