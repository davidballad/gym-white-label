import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Contract for Firebase Auth operations.
abstract class FirebaseAuthDatasource {
  Future<UserModel> signInWithEmail(String email, String password);
  Future<UserModel> signUpWithEmail(String email, String password, String name);
  Future<void> signOut();
  Stream<UserModel?> get currentUser;
}

/// Implementation using Firebase Auth + Firestore for user profiles.
class FirebaseAuthDatasourceImpl implements FirebaseAuthDatasource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  FirebaseAuthDatasourceImpl({
    required this.firebaseAuth,
    required this.firestore,
  });

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    final credential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _getUserProfile(credential.user!.uid);
  }

  @override
  Future<UserModel> signUpWithEmail(
      String email, String password, String name) async {
    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user!.updateDisplayName(name);

    // Create Firestore user doc with pending status per payment_gatekeeper skill
    final userModel = UserModel(
      uid: credential.user!.uid,
      email: email,
      displayName: name,
      role: 'member',
      membershipStatus: 'pending',
      subscriptionType: 'none',
    );

    await firestore
        .collection('users')
        .doc(credential.user!.uid)
        .set(userModel.toFirestore());

    return userModel;
  }

  @override
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  @override
  Stream<UserModel?> get currentUser {
    return firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _getUserProfile(firebaseUser.uid);
    });
  }

  /// Fetch the full Firestore profile for a given uid.
  Future<UserModel> _getUserProfile(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    // Fallback: if Firestore doc doesn't exist yet, create one
    final firebaseUser = firebaseAuth.currentUser!;
    final model = UserModel(
      uid: uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      role: 'member',
      membershipStatus: 'pending',
      subscriptionType: 'none',
    );
    await firestore.collection('users').doc(uid).set(model.toFirestore());
    return model;
  }
}
