import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart'
    show EdgeInsets, BorderRadius, Divider, Theme;

class WorkspaceTabStyles {
  final double listDividerHeight = 0.5;
  final EdgeInsets workspaceTileMargin =
      EdgeInsets.symmetric(horizontal: 10.0, vertical: 7.0);
  final double workspaceTileImageSize = 50.0;
  final double dialogButtonHorizontalButton = 40.0;
  final EdgeInsets dialogInputVerticalSpace =
      EdgeInsets.symmetric(vertical: 20.0);
  final BorderRadius mainBorderRadius = BorderRadius.circular(100.0);
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10.0);
  final Divider divider = Divider(
      height: 30.0,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor);
  final double iconWidth = 30.0;
  final double uploadIconSize = 40;
}
