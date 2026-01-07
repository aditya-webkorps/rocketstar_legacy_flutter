import 'package:flutter/material.dart'
    show
        TextButton,
        Offset,
        EdgeInsets,
        BoxConstraints,
        Size,
        ButtonStyle,
        BorderRadius,
        RoundedRectangleBorder;

class EditPlaylistStyles {
  final EdgeInsets saveButtonMarginTop = EdgeInsets.only(top: 10.0);
  final double saveButtonWidthFactor = 0.75;
  final double appbarHeight = 55.0;
  final EdgeInsets textFieldsMargin= EdgeInsets.symmetric(vertical: 5.0, horizontal: 20);
  final double textFieldsWidthFactor = 0.7;
  final double dropdownUnderlineHeight = 1.0;
  final EdgeInsets dropdownVerticalMargin = EdgeInsets.symmetric(vertical: 20);
  final double circleButtonsBorderWidth = 0.5;
  final double circleButtonsSize = 60.0;
  final BorderRadius circleButtonsBorderRadius = BorderRadius.circular(60.0);
  final double circleButtonsBlurRadius = 2.0;
  final double circleButtonsSpreadRadius = 1.2;
  final Offset circleButtonsOffset = Offset(0, 5);
  final double circleButtonRightMargin = 10.0;
  final double circleButtonsMarginVertical = 10.0;
  final double slideSectionVerticalMargin = 15.0;
  final double slideSectionButtonBorderRadius = 100.0;
  final double slideSectionButtonBorderWidth = 1.0;
  final double slideSectionButtonPaddingVertical = 7.0;
  final double slideSectionButtonIconPaddingRight = 5.0;
  final double slidesDeviderHeight = 1.0;
  final double sliverAppBarHeight = 200.0;
  final double slideButtonsMarginVertical = 15.0;
  final double outlineButtonsHeight = 40.0;
  final double saveButtonPaddingVertical = 10.0;
  final double fabIconWidth = 35.0;
  final double toolButtonsPaddingHorizontal = 5.0;
  final double backToChannelsBottonPaddingHorizontal = 3.0;
  final double backToChannelsBottonPaddingRight = 5.0;
  final double backToChannelsBottonIconSize = 22.0;
  final double lockButtonSplashRadius = 30.0;
  final ButtonStyle flatButtonStyle = TextButton.styleFrom(
    elevation: 3,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
    ),
    minimumSize: Size(10, 10),
  );

  final lockButtonconstraints = BoxConstraints(
    maxHeight: 40,
    minHeight: 40,
    minWidth: 40,
    maxWidth: 40,
  );
}
