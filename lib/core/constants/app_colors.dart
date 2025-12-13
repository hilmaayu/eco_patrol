import 'package:flutter/material.dart';

class AppColors {
  // --- PRIMARY THEME ---
  static const Color primary = Colors.green;
  static final Color primaryDark = Colors.green[700]!;
  static final Color primaryLight = Colors.green[100]!;
  static final Color primarySubtle = Colors.green[50]!;

  // --- SECONDARY THEME ---
  static const Color secondary = Colors.blue;
  static final Color secondaryDark = Colors.blue[900]!;
  static final Color secondaryLight = Colors.blue[100]!;
  static final Color secondarySubtle = Colors.blue[50]!;
  static final Color secondaryBorder = Colors.blue[200]!;

  // --- STATUS COLORS ---
  static const Color pending = Colors.orange;
  static final Color pendingDark = Colors.orange[900]!;
  static final Color pendingSubtle = Colors.orange[50]!;
  static final Color pendingBorder = Colors.orange[200]!;
  static const Color completed = Colors.green;

  // --- NOTE COLORS ---
  static final Color noteBackground = Colors.amber[50]!;
  static final Color noteBorder = Colors.amber[200]!;
  static final Color noteIcon = Colors.amber[800]!;

  // --- UI COLORS ---
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color error = Colors.red;
  static final Color errorSubtle = Colors.red[50]!;

  // --- Form Label & Input ---
  static final Color labelLight = Colors.grey[800]!;
  static final Color labelDark = Colors.grey[300]!;
  static final Color inputFillLight = Colors.grey[50]!;
  static final Color inputFillDark = Color(0xFF2C2C2C);

  // --- GREYSCALE & TEXT ---
  static final Color grey50 = Colors.grey[50]!;
  static final Color grey100 = Colors.grey[100]!;
  static final Color grey200 = Colors.grey[200]!;
  static final Color grey300 = Colors.grey[300]!;
  static final Color grey400 = Colors.grey[400]!;
  static const Color greyIcon = Colors.grey;
  static final Color textGrey = Colors.grey[600]!;
  static final Color greyText = Colors.grey[600]!;
  static final Color textDark = Colors.grey[800]!;

  // --- DARK MODE ---
  static const Color scaffoldDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);

  // --- ROLES ---
  static final Color adminBg = Colors.orange[100]!;
  static final Color adminText = Colors.orange[900]!;
  static final Color wargaBg = Colors.blue[100]!;
  static final Color wargaText = Colors.blue[900]!;
}
