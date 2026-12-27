import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/repositories/auth_repository.dart';

// Keeps the signed-in user and their Firestore document (role + status).
// The router listens to it to send each role to its own screens.
class Session extends ChangeNotifier {
  final AuthRepository repo;

  User? user;
  AppUserDoc? profile;
  bool loading = true;
  bool seenOnboarding = false;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUserDoc?>? _docSub;

  Session(this.repo) {
    _authSub = repo.authChanges().listen((u) {
      user = u;
      _docSub?.cancel();
      if (u == null) {
        profile = null;
        loading = false;
        notifyListeners();
        return;
      }
      loading = true;
      notifyListeners();
      _docSub = repo.userDoc(u.uid).listen((doc) {
        profile = doc;
        loading = false;
        notifyListeners();
      }, onError: (_) {
        loading = false;
        notifyListeners();
      });
    });
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    seenOnboarding = prefs.getBool('seenOnboarding') ?? false;
  }

  Future<void> markOnboardingSeen() async {
    seenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
  }

  String get uid => user?.uid ?? '';
  String get role => profile?.role ?? '';
  String get name => profile?.displayName ?? user?.displayName ?? '';

  @override
  void dispose() {
    _authSub?.cancel();
    _docSub?.cancel();
    super.dispose();
  }
}
