import 'package:flutter/material.dart' show EdgeInsets, BorderRadius;

class CalendarViewStyles {
  final double chartItemsBorderWidth = 0.5;
  double hourSectionWidth = 70.0;
  final double chartLeadingWidth = 50.0;
  final double weekdaysRowHeight = 40.0;
  final EdgeInsets chartBodyMarginVertical =
      EdgeInsets.symmetric(vertical: 10.0);
  double chartHoursSectionHeight = 16.0;
  final double weekdaysSectionHeight = 13.0;
  final double chartHoursSectionMaxHeight = 25.0;
  final double scheduledPlaylistSpace = 3.0;
  final BorderRadius scheduledPlaylistBorderRadius = BorderRadius.circular(5.0);
  final EdgeInsets scheduledPlaylistNamePadding =
      EdgeInsets.only(top: 5, left: 10);
  final EdgeInsets hoursHorizontalPadding = EdgeInsets.symmetric(horizontal: 7);
}
