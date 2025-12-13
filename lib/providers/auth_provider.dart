import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_strings.dart';

final authProvider = ChangeNotifierProvider.autoDispose<AuthProvider>((ref) {
  return AuthProvider(ref);
});

class AuthProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _currentUserData;
  Map<String, dynamic>? get currentUser => _currentUserData;

  bool _isSessionChecked = false;
  bool get isSessionChecked => _isSessionChecked;

  // Constructor sederhana
  AuthProvider(Ref ref);

  // --- HELPER HASH PASSWORD ---
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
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
        'password': hashedPassword,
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
        return AppStrings.errorLogin;
      }

      final data = doc.data()!;

      // Hash input password dan bandingkan dengan database
      String inputHash = _hashPassword(password);

      if (data['password'] != inputHash) {
        return AppStrings.errorLogin;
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
