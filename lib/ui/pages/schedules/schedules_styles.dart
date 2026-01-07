import 'package:flutter/material.dart' show EdgeInsets, BorderRadius;

class ScheduleStyles {
  final double appbarHeight = 55.0;
  final double fabIconWidth = 35.0;
  final double bottomSheetHeight = 200.0;
  final BorderRadius bottomSheetButtonBorderRadius = BorderRadius.circular(200);
  final double bottomSheetButtonSizeFactor = 0.25;
  final EdgeInsets bottomSheetButtonPaddingAll = EdgeInsets.all(20);
  final EdgeInsets bottomSheetTitlePadding =
      EdgeInsets.symmetric(horizontal: 15.0, vertical: 10);
  final EdgeInsets bottomSheetNamesPaddingTop = EdgeInsets.only(top: 7.0);
  double bottomSheetMinHeightFactor = 0.2;
  double bottomSheetMaxHeightFactor = 0.65;
  final double dranHandleSectionHeight = 30.0;
  final double appbarPreferredSize = 55.0;
}
