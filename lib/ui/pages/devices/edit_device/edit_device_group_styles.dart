import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart'
    show EdgeInsets, BorderRadius, Divider, Theme, RoundedRectangleBorder;

class EditDeviceGroupStyles {
  final EdgeInsets createButtonVerticalMargin =
      EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets createButtonPadding =
      EdgeInsets.symmetric(vertical: 12, horizontal: 50);
  final BorderRadius createButtonBorderRadius = BorderRadius.circular(50);
  final double uploadIconSize = 40;
  final double topBarHeight = 55.0;
  final BorderRadius previewButtonBorderRadius = BorderRadius.circular(55.0);
  final double previewButtonBorderWidth = 1.0;
  final double calendarViewHeightFactor = 0.7;
  final EdgeInsets loadingPaddingAll = EdgeInsets.all(10);
  final int animationDurationInMilliseconds = 300;
  final EdgeInsets headerPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 10);
  final double iconWidth = 30.0;
  final Divider divider = Divider(
      height: 30.0,
      color: Theme.of(GlobalContext.context).scaffoldBackgroundColor);
  final EdgeInsets deletingContentMarginVertical =
      EdgeInsets.symmetric(vertical: 10);
  final EdgeInsets groupSettingsMargin = EdgeInsets.all(10.0);
  final double backButtonWidthFactor = 2.0;
  final double deviceTileHeight = 77.0;
  final EdgeInsets deviceItemIconMarginAll = EdgeInsets.all(7.0);
  final double deviceImageSize = 70.0;
  final EdgeInsets deviceInfoMarginLeft = EdgeInsets.only(left: 10.0);
  final BorderRadius deviceImageBorderRadius = BorderRadius.circular(15.0);
  final double deviceFavoriteIconSize = 22.0;
  final int maxSimultaneousDrags = 1;
  final double cardElevation = 0.1;
  final EdgeInsets cardPadding = EdgeInsets.all(8.0);
  final double dropdownUnderlineHeight = 1.0;
  final EdgeInsets dropdownMargin = EdgeInsets.all(10.0);
  final EdgeInsets textFieldsMargin =
      EdgeInsets.symmetric(horizontal: 10.0, vertical: 5);
  final double textFieldsWidthFactor = 0.7;
  final double widthFactor = 0.5;
  final double imageHeightsize = 150;
  final double addImageButtonHeight = 50;
  final BorderRadius deviceSectionButtonBorderRadius =
      BorderRadius.circular(100.0);
  final RoundedRectangleBorder confirmationDialogBorder =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));
  final RoundedRectangleBorder confirmationDialogButtonBorder =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(50));
  final double deviceSectionButtonBorderWidth = 1.0;
  final EdgeInsets deviceSectionButtonPaddingVertical =
      EdgeInsets.symmetric(vertical: 7);
  final EdgeInsets deviceSectionButtonIconPaddingRight =
      EdgeInsets.only(right: 10.0);
  final EdgeInsets confirmationDialogTitlePadding =
      EdgeInsets.symmetric(vertical: 20);
  final double outlineButtonsHeight = 30.0;
  final double outlineButtonsWidth = 60.0;
  final double editChannelButtonBorderWidth = 1.0;
  final BorderRadius editChannelButtonBorderRadius = BorderRadius.circular(50.0);
  final EdgeInsets editChannelPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 5.0);
  final EdgeInsets confirmationDialogPadding =
      EdgeInsets.symmetric(vertical: 30, horizontal: 15);
  final EdgeInsets backToDevicesBottonPaddingHorizontal =
      EdgeInsets.only(left: 5, right: 5);
  final EdgeInsets assignScheduleButtonPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 4);
  final EdgeInsets previewButtonPaddingHorizontal =
      EdgeInsets.symmetric(horizontal: 7);
  final double backToDevicesBottonIconSize = 22.0;
}
