import 'package:flutter/material.dart' show EdgeInsets, BorderRadius;

class DraggableDeviceTileStyles {
  double deviceTileHeight = 77.0;
  final double deviceTileMinHeight = 77.0;
  final double deviceTileMaxHeight = 130.0;
  final EdgeInsets deviceItemIconMarginAll = EdgeInsets.all(7.0);
  final double deviceImageSize = 70.0;
  final BorderRadius deviceImageBorderRadius = BorderRadius.circular(15.0);
  final int maxSimultaneousDrags = 1;
  final int minSimultaneousDrags = 0;
  final BorderRadius deviceSectionButtonBorderRadius =
      BorderRadius.circular(100.0);
  final double deviceSectionButtonBorderWidth = 1.0;
  final double outlineButtonsHeight = 35.0;
  final double outlineButtonsWidth = 60.0;
  final EdgeInsets columnViewPaddingHorizontalInDetailsView =
      EdgeInsets.symmetric(horizontal: 10.0);
}
