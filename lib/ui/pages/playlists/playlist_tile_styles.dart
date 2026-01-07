import 'package:flutter/material.dart';

class PlaylistTileStyles {
  double playlistTileHeight = 120.0;
  final double landscapeOrientationTileHeight = 120.0;
  final double portraitOrientationTileHeight = 90.0;
  final double imageWidthFactor = 0.25;
  final double imageVerticalMarginFactor = 0.1;
  final double favoriteIconSize = 22.0;
  final double iconPaddingAll = 4.0;
  final EdgeInsets playlistTileMetadataPadding =
      EdgeInsets.symmetric(vertical: 4, horizontal: 5);
  final double imageMarginAll = 7.0;
  final BorderRadius imageBorderRadius = BorderRadius.circular(7.0);
  final int channelNameMaxLine = 3;
  final int descriptionMaxLine = 2;
  final BorderRadius mainBorderRadius = BorderRadius.circular(100.0);
  final double playlistSectionButtonBorderWidth = 1.0;
  final double playlistSectionButtonPaddingVertical = 7.0;
  final double playlistSectionButtonIconPaddingRight = 10.0;
  final double outlineButtonsHeight = 35.0;
  final double lockButtonSplashRadius = 30.0;
  final double tileShadowSectionHeight = 7.0;
  final ButtonStyle flatButtonStyle = TextButton.styleFrom(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(100),
    ),
    minimumSize: Size(10, 10),
  );

  final BoxConstraints lockButtonConstraints = BoxConstraints(
    maxHeight: 40,
    minHeight: 40,
    minWidth: 40,
    maxWidth: 40,
  );
}
