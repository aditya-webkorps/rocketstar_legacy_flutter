// final double appbarLogoWidthFactor = 0.4;
// const double appbarElevation = 0;
import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';

class HomePageStyles {
  final double popularSlidePaddingRight = 20.0;
  final EdgeInsets contentMarginVertical = EdgeInsets.symmetric(vertical: 15.0);
  double chartSize = 150.0;
  final double chartSizeMin = 150.0;
  final double chartSizeMax = 250.0;
  final EdgeInsets popularPlaylistTitleVerticalPadding =
      EdgeInsets.symmetric(vertical: 5.0);
  final EdgeInsets popularSlidesHorizontalPadding =
      EdgeInsets.symmetric(horizontal: 7);
  final EdgeInsets chartsVerticalMargin = EdgeInsets.symmetric(vertical: 14);
  final EdgeInsets popularPlaylistsVerticalSpacing =
      EdgeInsets.symmetric(vertical: 10.0);
  final double playlistCommentImageHeight = 70.0;
  final double playlistCommentVerticalPadding = 7.0;
  final double playlistCommentHorizontalPadding = 0.0;
  int pieChartFontSize = 12;
  final int pieChartFontMinSize = 12;
  final int pieChartFontMaxSize = 20;
  final double registerDeviceButtonVerticalMargin = 10;
  final double registerDeviceButtonVerticalPadding = 12;
  final double registerDeviceButtonHorizontalPadding = 50;
  final double registerDeviceButtonBorderRadius = 50;
  final double deviceTileHeight = 77.0;
  final double deviceItemIconMarginAll = 7.0;
  final double deviceImageSize = 60.0;
  final double deviceInfoMarginLeft = 10.0;
  final BorderRadius deviceImageBorderRadius = BorderRadius.circular(15.0);
  final double deviceFavoriteIconSize = 22.0;
  final int maxSimultaneousDrags = 1;
  final double titleCardElevation = 10;
  final double contentCardElevation = 1;
  final EdgeInsets titleHorizontalPadding =
      EdgeInsets.symmetric(horizontal: 10);
  final EdgeInsets contentPadding = const EdgeInsets.symmetric(horizontal: 8.0);
  final EdgeInsets titleTopMargin = EdgeInsets.only(top: 1.0);
  final EdgeInsets pieChartMargin = EdgeInsets.only(left: 5, top: 5);
  final Radius titleBorderRadius = Radius.circular(7.0);
  final double titleBorderWidth = 0.5;
  final EdgeInsets newestDeviceTileVerticalSpacing =
      EdgeInsets.symmetric(vertical: 10.0);
  final double newestDeviceTitleLeftPadding = 10.0;
  final EdgeInsets contentHeadersPaddingVertical =
      EdgeInsets.symmetric(vertical: 15);
  final double popularSlidesTableWidthFactor = 0.35;
  final double messageSectionHeight = 35.0;
  final int mailisonStepSize = 7;
  final double badgeRightPosition = -7;
  final double badgeTopPosition = -4;
  final double badgePaddingMin = 6;
  final double badgePaddingMax = 8;
  List<BoxShadow> boxShadow = [
    BoxShadow(
      blurRadius: 5,
      spreadRadius: 0.1,
      offset: Offset(0, -0.5),
      color: Theme.of(GlobalContext.context).disabledColor,
    ),
  ];
  final EdgeInsets createPlayerItemPadding = EdgeInsets.only(top: 20);
  final EdgeInsets createPlayerItemImagePadding = EdgeInsets.all(7);
  final EdgeInsets messageIconPadding = EdgeInsets.only(top: 5, right: 14);
  final double createPlayerItemBorderWidth = 1.5;
  final RoundedRectangleBorder createPlayerItemShape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));
  final BorderRadius badgeBorderRadius = BorderRadius.circular(100);
  double createPlayerImageSize = 70.0;
  final double markerSize = 40;
  final BoxDecoration playlistDecoration = BoxDecoration(
    color: Theme.of(GlobalContext.context).scaffoldBackgroundColor,
    border: Border.all(
        color: Theme.of(GlobalContext.context)
            .hintColor
            .withOpacity(AppThemes.OPACITY_MIDDLE),
        width: 0.5),
    borderRadius: BorderRadius.only(
      topLeft: const Radius.circular(7),
      topRight: const Radius.circular(7),
    ),
    boxShadow: [
      BoxShadow(
        blurRadius: 5,
        spreadRadius: 0.1,
        offset: Offset(0, -0.5),
        color: Theme.of(GlobalContext.context).disabledColor,
      ),
    ],
  );

  final RoundedRectangleBorder cardRadius = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      bottomLeft: Radius.circular(4),
      bottomRight: Radius.circular(4),
    ),
  );

  final EdgeInsets playlistPadding = EdgeInsets.symmetric(vertical: 15);
}
