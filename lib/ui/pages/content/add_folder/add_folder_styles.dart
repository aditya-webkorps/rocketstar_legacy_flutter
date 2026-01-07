import 'package:flutter/material.dart' show EdgeInsets, BorderRadius;

class AddFolderStyles {
  final EdgeInsets crateButtonTopPadding = EdgeInsets.only(top: 20.0);
  final EdgeInsets createButtonVerticalMargin =
      EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets createButtonPadding =
      EdgeInsets.symmetric(vertical: 12, horizontal: 50);
  final BorderRadius createButtonBorderRadius = BorderRadius.circular(50);
  final EdgeInsets loadingPaddingAll = EdgeInsets.all(10);
  final int animationDurationInMilliseconds = 300;
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10.0);
  final EdgeInsets deletingContentMarginVertical =
      EdgeInsets.symmetric(vertical: 10.0);
  final double folderIconSize = 50.0;
}
