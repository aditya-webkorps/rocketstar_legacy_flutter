import 'package:flutter/material.dart' show EdgeInsets, Container, BorderRadius;

class ContentPageStyles {
  final double searchButtonMinSize = 0.0;
  final double fabIconWidth = 35.0;
  final double bottomSheetHeight = 200.0;
  final BorderRadius bottomSheetButtonBorderRadius =
      BorderRadius.circular(200.0);
  final double bottomSheetButtonSizeFactor = 0.25;

  final double bottomSheetNamesPaddingTop = 7.0;
  final double appbarPreferredSize = 55.0;
  final EdgeInsets movableButtonsPadding = EdgeInsets.only(bottom: 20);
  final EdgeInsets movableButtonsPaddingAll = EdgeInsets.all(20);
  final EdgeInsets bottomSheetTitlePadding =
      EdgeInsets.symmetric(vertical: 15, horizontal: 10);
  final Container emptyWidget = Container(width: .0, height: .0);
}
