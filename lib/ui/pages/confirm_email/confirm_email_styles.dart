import 'package:boldcast_v3/base/base.dart' show GlobalContext;
import 'package:flutter/material.dart'
    show EdgeInsets, BorderRadius, BoxDecoration, Theme, Border, SizedBox;

class ConfirmEmailStyles {
  final double appBarHeight = 60.0;
  final double iconsSize = 50.0;
  final double appBarElevation = 0.0;
  final BorderRadius buttonBorderRadius = BorderRadius.circular(50.0);

  final BoxDecoration iconsDecoration = BoxDecoration(
    border: Border.all(
      width: 1,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor,
    ),
    borderRadius: BorderRadius.circular(100),
  );

  final EdgeInsets iconsMargin = EdgeInsets.all(5);
  final EdgeInsets buttonsTextMargin =
      EdgeInsets.symmetric(vertical: 10, horizontal: 10);
  final EdgeInsets continueButtonMargin = EdgeInsets.fromLTRB(0, 50, 0, 0);
  final EdgeInsets contentPadding = EdgeInsets.fromLTRB(50, 50, 50, 0);

  final EdgeInsets iconsPadding = EdgeInsets.all(10);
  final EdgeInsets resendTextFieldPadding = EdgeInsets.fromLTRB(0, 0, 0, 20);
}
