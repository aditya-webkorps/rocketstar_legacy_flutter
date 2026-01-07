import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';

class ScheuleItemStyles {
  final EdgeInsets scheduleItemMargin = EdgeInsets.symmetric(
    vertical: 10,
    horizontal: 10,
  );
  final EdgeInsets inputRightPadding = EdgeInsets.only(right: 7);

  final BorderRadius itemBorderRadius = BorderRadius.circular(7);
  final double underlineBorderWidth = 1.0;
  final double dropdownHeight = 65.0;

  final List<BoxShadow> itemBoxShadows = [
    BoxShadow(
      color: Theme.of(GlobalContext.context)
          .disabledColor
          .withOpacity(AppThemes.OPACITY_MIDDLE),
      blurRadius: 7,
      spreadRadius: 7,
    )
  ];
}
