import 'package:flutter/material.dart' show EdgeInsets, BorderRadius, Duration;

class EditContentStyles {
  final EdgeInsets createButtonVerticalMargin =
      EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets createButtonPadding =
      EdgeInsets.symmetric(vertical: 12, horizontal: 50);

  final BorderRadius createButtonBorderRadius = BorderRadius.circular(50);
  final double uploadIconSize = 40;
  final EdgeInsets loadingPaddingAll = EdgeInsets.all(10);
  final int animationDurationInMilliseconds = 300;
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10.0);
  final EdgeInsets deletingContentMarginVertical =
      EdgeInsets.symmetric(vertical: 10.0);
  final double iconWidth = 30.0;
  final double deviderHeight = 30.0;
  final Duration animationDuration = Duration(milliseconds: 300);
}
