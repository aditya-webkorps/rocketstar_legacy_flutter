import 'package:flutter/material.dart' show BorderRadius, EdgeInsets;

class UsersTabStyles {
  final EdgeInsets inviteButtonVerticalMargin =
      EdgeInsets.symmetric(vertical: 20.0);
  final EdgeInsets inviteButtonVerticalPadding =
      EdgeInsets.symmetric(vertical: 10.0, horizontal: 50);
  final EdgeInsets contentMargin =
      EdgeInsets.symmetric(horizontal: 20.0, vertical: 10);
  final EdgeInsets membersSectionMargin =
     EdgeInsets.only(bottom: 20);
  final EdgeInsets membersAndInvitationHeadersMargin =
    EdgeInsets.only(bottom: 15);
  final EdgeInsets memberTileEmailSectionPadding =
    EdgeInsets.only(left: 20, right: 10);
  final BorderRadius mainBorderRadius = BorderRadius.circular(100.0);
  final double listSeparatorHeight = 10.0;
  final double circleAvatarRadius = 35.0;
}
