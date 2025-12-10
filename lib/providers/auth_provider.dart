// lib/providers/auth_provider.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'reports_provider.dart';

final authProvider = ChangeNotifierProvider.autoDispose<AuthProvider>((ref) {
  return AuthProvider(ref);
});

class AuthProvider with ChangeNotifier {
  final Ref _ref;

  // instance firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  AuthProvider(this._ref) {
    _auth.authStateChanges().listen((User? user) {
      notifyListeners();
    });
  }

  // login
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _ref.invalidate(userRoleProvider);

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Gagal Login";
    } catch (e) {
      return "Terjadi kesalahan tidak dikenal";
    }
  }

  // register, default rolenhya 'warga'
  Future<String?> register(
    String email,
    String password, {
    String role = 'warga',
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null) {
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'email': email,
          'role': role,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Gagal Register";
    } catch (e) {
      return "Gagal Register: $e";
    }
  }

  // logout
  Future<void> logout() async {
    await _auth.signOut();
    _ref.invalidate(userRoleProvider);
    notifyListeners();
  }

  // fungsi cek role user untuk membedakan dashborad admin dengan warga
  Future<String> getUserRole() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          String role = doc.get('role') ?? 'warga';
          return role.toLowerCase();
        }
      } catch (e) {
        print("Error ambil role: $e");
      }
    }
    return 'warga';
  }
}
