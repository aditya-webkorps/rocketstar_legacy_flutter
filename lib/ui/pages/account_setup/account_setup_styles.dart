import 'package:boldcast_v3/base/base.dart' show GlobalContext;
import 'package:flutter/material.dart'
    show EdgeInsets, BorderRadius, BoxDecoration, Theme, Border, SizedBox;

class AccountSetupStyles {
  final double appBarHeight = 60.0;
  final double backgroungImageWidthFactor = 0.9;
  final double appbarIconWidthFactor = 0.35;
  final BorderRadius buttonBerderRadius = BorderRadius.circular(50.0);
  final EdgeInsets buttonMargin =
      EdgeInsets.symmetric(vertical: 10, horizontal: 20);
  final double appbarElevation = 0.0;
  final double accountNameWidth = 300.0;
  final double logoHeight = 50.0;
  final EdgeInsets accountNamePadding = EdgeInsets.all(10);
  final EdgeInsets createMessageMargin = EdgeInsets.fromLTRB(0, 100, 0, 0);
  final SizedBox divider = SizedBox(height: 100);
  final double iconsSize = 50.0;
  final double loginBackground = 400;

  final BoxDecoration iconsDecoration = BoxDecoration(
    border: Border.all(
      width: 1,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor,
    ),
    borderRadius: BorderRadius.circular(100),
  );

  final EdgeInsets iconsMargin = EdgeInsets.all(5);

  final EdgeInsets iconsPadding = EdgeInsets.all(10);
}
