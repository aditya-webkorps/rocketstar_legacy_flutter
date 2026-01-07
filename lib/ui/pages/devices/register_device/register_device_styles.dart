import 'package:flutter/material.dart' show EdgeInsets, BorderRadius, Divider;

class RegisterDeviceStyles {
  final EdgeInsets claimButtonMargin =
      EdgeInsets.symmetric(vertical: 10, horizontal: 50);
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10);
  final EdgeInsets textFieldsMargin = EdgeInsets.symmetric(vertical: 5);
  final Divider divider = Divider(height: 30.0);
  final BorderRadius claimButtonBorderRadius = BorderRadius.circular(50.0);
  final double textFieldsWidthFactor = 0.7;
  final double dropdownUnderlineHeight = 1.0;
  final EdgeInsets dropdownVerticalMargin =
      EdgeInsets.symmetric(vertical: 20.0);
  final double widthFactor = 0.5;
  final double imageHeightsize = 50;
  final double addImageButtonHeight = 50;
  final double qrScannerImagesize = 40;
  final EdgeInsets qrScannerMarginVertical =
      EdgeInsets.symmetric(vertical: 20.0);
  final double imageWidthFactorInLandscapeIpad = 0.25;
  final double imageWidthFactorInIpad = 0.3;
  final int registrationCodeFlexFactor = 35;
  final int registrationCodeSpacerFlexFactor = 2;
  final int registrationCodeQRFlexFactor = 6;
}
