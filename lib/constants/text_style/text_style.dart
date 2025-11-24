import 'package:flutter/painting.dart';
import 'package:hive_exmaple/utils/color.dart';

class AppTextStyles {
  AppTextStyles._();

  static const String _fontFamily = 'Roboto';

  // HEADLINES
  static const TextStyle headline1 = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.white,
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle headline2 = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textDark,
    fontSize: 20.0,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle headline3 = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textDark,
    fontSize: 18.0,
    fontWeight: FontWeight.w500,
  );

  // BODY TEXT
  static const TextStyle bodyRegular = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textDark,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodyRegularGrey = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textGrey,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textDark,
    fontSize: 16.0,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textDark,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmallGrey = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textGrey,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
  );

  // BUTTON TEXT
  static const TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.white,
    fontSize: 20.0,
    fontWeight: FontWeight.bold,
  );

  // CAPTION & OVERLINE
  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.textGrey,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle overdue = TextStyle(
    fontFamily: _fontFamily,
    color: AppColor.overdueRed,
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
  );
}
