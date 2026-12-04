import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'ojasgore',
  );

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveUserProfile({
    required String name,
    required String phone,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw 'No logged-in user found. Please login again.';
    }

    try {
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': user.email,
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _getFirestoreErrorMessage(e.code);
    } catch (_) {
      throw 'Could not save your profile. Please try again.';
    }
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = _auth.currentUser;

    if (user == null) return null;

    try {
      final document = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();

      return document.data();
    } on FirebaseException catch (e) {
      throw _getFirestoreErrorMessage(e.code);
    } catch (_) {
      throw 'Could not load your profile. Please try again.';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  String _getFirestoreErrorMessage(String code) {
    switch (code) {
      case 'permission-denied':
        return 'You do not have permission to save or read this profile. Check Firestore security rules.';
      case 'unauthenticated':
        return 'You are not logged in. Please login again.';
      case 'unavailable':
        return 'Firestore is temporarily unavailable. Please check your internet connection and try again.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      case 'deadline-exceeded':
        return 'The request took too long. Please try again.';
      case 'resource-exhausted':
        return 'Too many requests. Please try again later.';
      case 'invalid-argument':
        return 'Some profile information is invalid. Please check your details.';
      case 'not-found':
        return 'Your profile was not found.';
      default:
        return 'Firestore error: $code';
    }
  }
}