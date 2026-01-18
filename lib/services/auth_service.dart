import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserModel?> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      UserModel newUser = UserModel(
        uid: userCredential.user!.uid,
        email: email,
        fullName: fullName,
        balance: 10000.0, // Initial balance
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(newUser.toMap());

      return newUser;
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get user data from Firestore
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user data: ${e.toString()}');
    }
  }

  // Update user balance
  Future<void> updateBalance(String uid, double newBalance) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'balance': newBalance,
      });
    } catch (e) {
      throw Exception('Failed to update balance: ${e.toString()}');
    }
  }

  // Search users by email or phone
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      QuerySnapshot emailQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: query)
          .get();

      QuerySnapshot phoneQuery = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: query)
          .get();

      List<UserModel> users = [];
      
      for (var doc in emailQuery.docs) {
        if (doc.id != currentUser?.uid) {
          users.add(UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
        }
      }
      
      for (var doc in phoneQuery.docs) {
        if (doc.id != currentUser?.uid && !users.any((u) => u.uid == doc.id)) {
          users.add(UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id));
        }
      }

      return users;
    } catch (e) {
      throw Exception('Failed to search users: ${e.toString()}');
    }
  }
}
