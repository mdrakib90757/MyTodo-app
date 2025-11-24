import 'package:flutter/material.dart';

class AppColor {
  AppColor._();
  static Color primaryColor = Colors.brown.shade400;
  static Color secondaryColor = Colors.brown.shade100;

  //ACCENT & NEUTRAL COLORS
  static const Color lightGreen = Color(0xFFEAFBF4);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color mediumGrey = Color(0xFFE0E0E0);
  static const Color darkGrey = Color(0xFFBDBDBD);

  //STATUS COLORS
  static const Color toDoGreen = Color(0xFF86D169);
  static const Color inProgressBlue = Color(0xFF5AC8FA);
  static const Color onReviewYellow = Color(0xFFF2C94C);
  static const Color closedGrey = Color(0xFF828282);
  static const Color overdueRed = Color(0xFFEB5757);
  static const Color overdueBackground = Color(0xFFFFEBEB);
  static const Color priorityMediumOrange = Color(0xFFF2994A);

  // TEXT COLORS
  static const Color textDark = Color(0xFF333333);
  static const Color textSlightlyDark = Color(0xFF4F4F4F);
  static const Color textGrey = Color(0xFF828282);
  static const Color textLight = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);

  //CHART & GRAPH COLORS
  static const Color chartLine = Color(0xFF27AE60);
  static const Color chartOverdue = Color(0xFFE74C3C);
  static const Color chartBackground = Color(0xFFFCEFF1);
}
