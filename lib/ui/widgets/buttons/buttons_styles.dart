import 'package:flutter/material.dart'
    show EdgeInsets, RoundedRectangleBorder, BorderRadius;

class ButtonStyles {
  final double buttonBorderRadius = 50;
  final EdgeInsets buttonVerticalMargin = EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: 50,
    vertical: 12,
  );

  final RoundedRectangleBorder border = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(50),
  );
}
