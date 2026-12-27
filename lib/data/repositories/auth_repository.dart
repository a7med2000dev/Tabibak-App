import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models.dart';

class AuthRepository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> authChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Stream<AppUserDoc?> userDoc(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((d) => d.exists ? AppUserDoc.fromDoc(d) : null);
  }

  Future<void> login(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await cred.user!.updateDisplayName(name.trim());
    await _db.collection('users').doc(cred.user!.uid).set({
      'role': 'patient',
      'status': 'active',
      'displayName': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> sendReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> changePassword(String current, String newPassword) async {
    final user = _auth.currentUser!;
    final cred = EmailAuthProvider.credential(email: user.email!, password: current);
    await user.reauthenticateWithCredential(cred);
    await user.updatePassword(newPassword);
  }

  Future<void> updateName(String name) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'displayName': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>> patientProfile() async {
    final uid = _auth.currentUser!.uid;
    final doc = await _db.collection('patientProfiles').doc(uid).get();
    return doc.data() ?? {};
  }

  Future<void> savePatientProfile(Map<String, dynamic> data) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('patientProfiles').doc(uid).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _db.clearPersistence().catchError((_) {});
  }
}

String authErrorKey(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'wrongCredentials';
      case 'email-already-in-use':
        return 'emailInUse';
      case 'weak-password':
        return 'weakPassword';
      case 'network-request-failed':
        return 'noInternet';
      case 'too-many-requests':
        return 'tooManyRequests';
    }
  }
  return 'genericError';
}
