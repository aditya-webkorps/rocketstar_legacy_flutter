import 'package:flutter/material.dart';

/// This class contains all app themes.
/// All app/text specific colors should be defined here.
/// Text widgets should get the themes from this class.
class AppThemes {
  static const String fontFamily = 'monserat';
  static const double OPACITY_LOW = 0.35;
  static const double OPACITY_MIDDLE = 0.5;
  static const double OPACITY_HIGH = 0.9;

  static const Color _white = Color(0xffffffff);
  static const Color _black = Color(0xff030104);
  static const Color _purple = Color(0xffCE37BA);
  static const Color _orange = Color(0xffF28C2B);
  static const Color _red = Color(0xffF21F3B);
  static const Color _grey = Color(0xffC9C9C9);
  static const Color _lightGrey = Color(0xffF5F5F5);
  static const Color _darkGrey = Color(0xffA3A3A3);
  static const Color _errorRed = Color(0xffF21F3B);
  static const Color _blue = Color(0xff499ee9);
  static const Color darkBlue = Color(0xff0078a8);
  static const Color lightBlue = Color(0xff70b2d3);
  static const Color lightGrey = Color(0xffd7d7d7);
  static const Color green = Colors.green;
  static const Color previewBackgroundColor = Color.fromRGBO(64, 64, 64, 1);

  // PieChart colors
  static const List<Color> pieChartColors = [
    Color.fromRGBO(168, 56, 93, 1),
    Color.fromRGBO(122, 163, 229, 1),
    Color.fromRGBO(162, 126, 168, 1),
    Color.fromRGBO(170, 227, 245, 1),
    Color.fromRGBO(173, 205, 237, 1),
    Color.fromRGBO(169, 89, 99, 1),
    Color.fromRGBO(135, 150, 192, 1),
    Color.fromRGBO(126, 211, 237, 1),
    Color.fromRGBO(80, 171, 204, 1),
    Color.fromRGBO(173, 104, 134, 1),
  ];

  // App default theme
  static get appTheme {
    return ThemeData(
      fontFamily: fontFamily,
      primaryColor: _purple,
      scaffoldBackgroundColor: _white,
      secondaryHeaderColor: _black,
      hintColor: _lightGrey,
      disabledColor: _grey,
      primaryColorLight: _orange,
      primaryColorDark: _red,
      colorScheme: ColorScheme.light(
        secondary: _darkGrey,
        error: _errorRed,
      ),
      indicatorColor: _blue,
      primaryTextTheme: TextTheme(
        titleMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _white,
          fontSize: 15,
        ),
        headlineLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_BOLD,
          color: _black,
          fontSize: 22,
        ),
        labelLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_BOLD,
          color: _white,
          fontSize: 20,
        ),
        titleLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _grey,
          fontSize: 17,
        ),
        bodySmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _darkGrey,
          fontSize: 19,
        ),
        labelSmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _darkGrey,
          fontSize: 16,
        ),
        displayLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_BLACK,
          color: _black,
          fontSize: 35,
        ),
        displayMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_BLACK,
          color: _black,
          fontSize: 25,
        ),
        bodyLarge: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_REGULAR,
          color: _darkGrey,
          fontSize: 30,
        ),
        titleSmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_REGULAR,
          color: _grey,
          fontSize: 11,
        ),
        displaySmall: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _black,
          fontSize: 12,
        ),
        bodyMedium: TextStyle(
          fontFamily: fontFamily,
          fontWeight: FONTWEIGHT_MEDIUM,
          color: _black,
          fontSize: 14,
        ),
      ),
    );
  }

  static LinearGradient ganttChartBackgroundGradient = LinearGradient(
    colors: [
      _orange.withAlpha(190),
      _red.withAlpha(190),
      _purple.withAlpha(190)
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient appbarBackgroundGradient = LinearGradient(
    colors: [
      _orange.withAlpha(220),
      _red.withAlpha(220),
      _purple.withAlpha(220)
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static LinearGradient primaryGradient = LinearGradient(
    colors: [_orange, _red, _purple],
  );
  static LinearGradient reversedGradient = LinearGradient(
    colors: [_red, _purple, _orange],
  );
  static LinearGradient horizontalGradient = LinearGradient(
    colors: [_orange, _purple],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const FontWeight FONTWEIGHT_THIN = FontWeight.w100;
  static const FontWeight FONTWEIGHT_EXTRA_LIGHT = FontWeight.w200;
  static const FontWeight FONTWEIGHT_LIGHT = FontWeight.w300;
  static const FontWeight FONTWEIGHT_REGULAR = FontWeight.w400;
  static const FontWeight FONTWEIGHT_MEDIUM = FontWeight.w500;
  static const FontWeight FONTWEIGHT_SEMI_BOLD = FontWeight.w600;
  static const FontWeight FONTWEIGHT_BOLD = FontWeight.w700;
  static const FontWeight FONTWEIGHT_EXTRA_BOLD = FontWeight.w800;
  static const FontWeight FONTWEIGHT_BLACK = FontWeight.w900;

  Color parseColorFromString(String? value) {
    Color _color = Colors.transparent;
    if (value == null) return _color;
    value = value.replaceAll('#', '0xff');
    int? _value = int.tryParse(value);
    if (_value != null) _color = Color(_value);
    return _color;
  }
}
