import 'dart:convert';
import 'package:crypto/crypto.dart'; // Pastikan sudah 'flutter pub add crypto'
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// HAPUS userRoleProvider DISINI KARENA BIKIN ERROR CIRCULAR
final authProvider = ChangeNotifierProvider.autoDispose<AuthProvider>((ref) {
  return AuthProvider(ref);
});

class AuthProvider with ChangeNotifier {
  // Ref sudah tidak disimpan karena tidak dipakai lagi untuk invalidate
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _currentUserData;
  Map<String, dynamic>? get currentUser => _currentUserData;

  bool _isSessionChecked = false;
  bool get isSessionChecked => _isSessionChecked;

  // Constructor sederhana
  AuthProvider(Ref ref);

  // --- HELPER HASH PASSWORD ---
  String _hashPassword(String password) {
    var bytes = utf8.encode(password); // Convert ke bytes
    var digest = sha256.convert(bytes); // Hash dengan SHA-256
    return digest.toString();
  }

  // --- MANUAL REGISTER ---
  Future<String?> register(
    String email,
    String password, {
    String role = 'warga',
  }) async {
    try {
      final cekUser = await _firestore.collection('users').doc(email).get();

      if (cekUser.exists) {
        return "Email sudah terdaftar!";
      }

      // Hash password sebelum simpan
      String hashedPassword = _hashPassword(password);

      await _firestore.collection('users').doc(email).set({
        'uid': email,
        'email': email,
        'password': hashedPassword, // Simpan yg sudah di-hash
        'role': role,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Simpan Sesi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);

      _currentUserData = {'uid': email, 'email': email, 'role': role};
      notifyListeners();

      return null;
    } catch (e) {
      return "Error Register: $e";
    }
  }

  // --- MANUAL LOGIN ---
  Future<String?> login(String email, String password) async {
    try {
      final doc = await _firestore.collection('users').doc(email).get();

      if (!doc.exists) {
        return "Email tidak ditemukan.";
      }

      final data = doc.data()!;

      // Hash input password dan bandingkan dengan database
      String inputHash = _hashPassword(password);

      if (data['password'] != inputHash) {
        return "Password salah.";
      }

      // Login Sukses
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', email);

      _currentUserData = data;
      // notifyListeners akan memicu update UI tanpa crash circular dependency
      notifyListeners();

      return null;
    } catch (e) {
      return "Error Login: $e";
    }
  }

  // --- MANUAL LOGOUT ---
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _currentUserData = null;
    notifyListeners();
  }

  // --- CEK SESI AWAL ---
  Future<void> checkLoginStatus() async {
    if (_isSessionChecked) return;

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');

    if (email != null) {
      final doc = await _firestore.collection('users').doc(email).get();
      if (doc.exists) {
        _currentUserData = doc.data();
      } else {
        await prefs.clear();
        _currentUserData = null;
      }
    } else {
      _currentUserData = null;
    }

    _isSessionChecked = true;
    notifyListeners();
  }
}
