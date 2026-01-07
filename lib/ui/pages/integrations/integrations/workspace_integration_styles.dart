import 'package:flutter/material.dart' show EdgeInsets;

class WorkspaceIntegrationStyles {
  final double separatorHeight = 0.7;
  final EdgeInsets bottomSheetTitlePadding =
      EdgeInsets.symmetric(vertical: 10, horizontal: 15);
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
