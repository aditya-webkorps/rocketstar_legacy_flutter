import 'package:flutter/material.dart' show Divider, EdgeInsets;

class RecipientsAndInvitationsStyles {
  final Divider separatorHeight = Divider(height: 0.7);
  final EdgeInsets bottomSheetTitlePaddingHorizontal = EdgeInsets.symmetric(horizontal:  15.0, vertical: 10);
  final double gridViewChildAspectMinRatio = 3.5;
  final double gridViewChildAspectMaxRatio = 4.5;
  double gridViewChildAspectRatio = 3.5;
  final int gridViewCrossAxisMaxCount = 2;
  final int gridViewCrossAxisMinCount = 1;
  int gridViewCrossAxisCount = 1;
  final EdgeInsets listHeaderPadding =
      EdgeInsets.symmetric(vertical: 4, horizontal: 7);
  final EdgeInsets invitationListPadding = EdgeInsets.only(bottom: 30);
}
