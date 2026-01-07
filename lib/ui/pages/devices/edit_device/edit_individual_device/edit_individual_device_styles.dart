import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show EdgeInsets, BorderRadius;

class EditIndividualDeviceStyles {
  final double orientationIconSize = 60;
  final double horizontalOrientationIconSize = 80;
  final BorderRadius orientationIconBorderRadius = BorderRadius.circular(10);
  final double addImageHeightsize = 130;
  final double addImageButtonHeight = 50;
  final double widthFactor = 0.5;
  final Divider divider = Divider(
      height: 30.0,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor);
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10.0);
  final double uploadIconSize = 40;
  final EdgeInsets orientationVerticalMargin =
      EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets textFieldsMarginHorizontal =
      EdgeInsets.symmetric(horizontal: 10.0);
  final double textFieldsWidthFactor = 0.7;
  final EdgeInsets notifiacationMargin =
      EdgeInsets.symmetric(horizontal: 10.0, vertical: 5);
  final EdgeInsets saveButtonMarginTop = EdgeInsets.only(top: 10.0);
  final double saveButtonWidthFactor = 0.5;
  final BorderRadius saveButtonBorderRadius = BorderRadius.circular(50.0);
  final EdgeInsets saveButtonverticalPadding =
      EdgeInsets.symmetric(vertical: 7);
  final double imageWidthFactorInLandscapeIpad = 0.25;
  final double imageWidthFactorInIpad = 0.3;
  final Duration animationDuration = Duration(milliseconds: 300);
}
