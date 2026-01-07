import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';

class AppBarStyles {
  final double appbarHeight = 65.0;
  final double appbarMessageHeight = 60.0;

  final double appbarHeightInIpad = 75.0;
  final double appbarMessageHeightInIpad = 75.0;

  final double appLogoHeight = 40.0;
  final int userInfoMaxLines = 1;
  final double appbarElevation = 0.0;
  final double iconsSize = 40.0;

  final BoxDecoration iconsDecoration = BoxDecoration(
    border: Border.all(
      width: 1,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor,
    ),
    borderRadius: BorderRadius.circular(100),
  );

  final EdgeInsets iconsMargin = EdgeInsets.all(7);
  final Color errorColor = Color(0xFFf28b2b);
  final Color messageColor = Color(0xFF499ee9);
}
