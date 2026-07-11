import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF4A42D4);
  static const Color primaryLight = Color(0xFFEEEDFF);

  static const Color background = Color(0xFFF8F7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFF5F4FF);

  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  static const Color catDesign = Color(0xFFFF6B6B);
  static const Color catEngineering = Color(0xFF4ECDC4);
  static const Color catMarketing = Color(0xFFFFBE0B);
  static const Color catData = Color(0xFF6BCB77);
  static const Color catOther = Color(0xFFC77DFF);

  static const Color statusApplied = Color(0xFF6C63FF);
  static const Color statusUnderReview = Color(0xFFF59E0B);
  static const Color statusShortlisted = Color(0xFF4ECDC4);
  static const Color statusAccepted = Color(0xFF10B981);
  static const Color statusRejected = Color(0xFFEF4444);
  static const Color statusClosed = Color(0xFF9CA3AF);

  static const LinearGradient featuredGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C63FF), Color(0xFF9B59B6)],
  );
}