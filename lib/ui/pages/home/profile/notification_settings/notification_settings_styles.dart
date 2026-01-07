import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart'
    show EdgeInsets, BorderRadius, Theme, Container;

class NotificationSettingsStyles {
  final EdgeInsets contentMarginHorizontal =
      EdgeInsets.symmetric(horizontal: 20.0);
  final BorderRadius saveButtonBorderRadius = BorderRadius.circular(100.0);
  final double switcherSectionHeight = 60.0;
  final EdgeInsets headerPaddingVertical = EdgeInsets.symmetric(vertical: 10);
  final Container divider = Container(
    height: 0.5,
    color: Theme.of(GlobalContext.context).secondaryHeaderColor,
  );
}
