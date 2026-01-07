import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

class FilesAndFoldersStyles {
  final double folderPressedOpacity = 0.07;
  final Alignment folderImageAlignement = Alignment(0, -0.5);
  final Alignment folderNameSectionAlignment = Alignment(0, 0.8);
  final double gridViewChildAspectRatio = 1.3;
  final int tabletGridViewCrossAxisCount = 4;
  final int tabletLanscapeModeGridViewCrossAxisCount = 5;
  final int phoneGridViewCrossAxisCount = 2;
  final int phoneLanscapeModeGridViewCrossAxisCount = 4;
  final double folderNameSectionHeight = 30.0;
  final int folderNameFlexFactor = 2;
  final double filePressedOpacity = 0.07;
  final double fileNameSectionHeight = 30.0;
  final int fileNameFlexFactor = 3;
  final EdgeInsets fileIconPadding =
      EdgeInsets.symmetric(vertical: 5, horizontal: 7);
  final double folderIconWidthFactor = 0.12;
  final EdgeInsets gridViewPaddingInPortrait =
      EdgeInsets.symmetric(vertical: 30);
  final EdgeInsets gridViewPaddingInLandscape =
      EdgeInsets.symmetric(vertical: 30);
  final EdgeInsets fileAndFolderIconPadding =
      EdgeInsets.symmetric(vertical: 7, horizontal: 10);
  final EdgeInsets fileAndFolderNamePadding =
      EdgeInsets.symmetric(vertical: 3, horizontal: 7);
  final EdgeInsets movableAndSelectableViewPadding = EdgeInsets.all(5);
  final double fileOpacityMax = 1;
  final double fileOpacityMin = 0.3;
  final double previewDialogMaxWidth = 0.7;
  final double previewDialogMinHeight = 0.4;
  final double previewDialogMaxHeight = 0.6;
  final int assetNameMaxLines = 4;
  final Duration dialogAnimationDuration = Duration(milliseconds: 300);
  final ImageFilter dialogImageFilter = ImageFilter.blur(sigmaX: 2, sigmaY: 2);
}
