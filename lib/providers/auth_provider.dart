import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- DEFINISI PROVIDER ---
final authProvider = ChangeNotifierProvider<AuthProvider>((ref) {
  return AuthProvider();
});

class AuthProvider with ChangeNotifier {
  // Instance Firebase
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Getter untuk user saat ini
  User? get currentUser => _auth.currentUser;

  // Constructor: Mendengarkan perubahan status login secara real-time
  AuthProvider() {
    _auth.authStateChanges().listen((User? user) {
      notifyListeners();
    });
  }

  // --- FUNGSI LOGIN ---
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Gagal Login";
    } catch (e) {
      return "Terjadi kesalahan tidak dikenal";
    }
  }

  // --- FUNGSI REGISTER (UPDATED) ---
  // Default role nya adalah 'warga'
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

  // --- FUNGSI LOGOUT ---
  Future<void> logout() async {
    await _auth.signOut();
    notifyListeners();
  }

  // --- FUNGSI CEK ROLE USER ---
  // Untuk membedakan tampilan Dashboard Admin vs Warga
  Future<String> getUserRole() async {
    User? user = _auth.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          return doc.get('role') ?? 'warga';
        }
      } catch (e) {
        print("Error ambil role: $e");
      }
    }
    return 'warga';
  }
}
