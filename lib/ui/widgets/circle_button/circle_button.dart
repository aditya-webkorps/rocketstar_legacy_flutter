import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/management/app_model.dart';
import 'package:boldcast_v3/ui/widgets/circle_button/circle_button_styles.dart';
import 'package:flutter/material.dart';

class CircleButton extends StatefulWidget {
  final Function()? onTap;
  final String title;
  final Color color;
  final String imageName;

  CircleButton({
    required this.color,
    required this.onTap,
    required this.title,
    required this.imageName,
  });

  @override
  _CircleButtonState createState() => _CircleButtonState();
}

class _CircleButtonState extends State<CircleButton> {
  final CircleButtonStyles _styles = CircleButtonStyles();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(),
        title(),
      ],
    );
  }

  Widget button() {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    _styles.bottomSheetButtonPaddingAll =
        _styles.bottomSheetButtonPaddingAllMin;
    if (screenWidth > screenHeight) {
      screenWidth = MediaQuery.of(context).size.height;
      screenHeight = MediaQuery.of(context).size.width;
    }
    if (AppModel().ui.deviceIsIpad) {
      _styles.bottomSheetButtonPaddingAll =
          _styles.bottomSheetButtonPaddingAllMax;
    }

    return Material(
      borderRadius: _styles.bottomSheetButtonBorderRadius,
      color:
          widget.onTap != null ? widget.color : Theme.of(context).colorScheme.secondary,
      child: InkWell(
        borderRadius: _styles.bottomSheetButtonBorderRadius,
        onTap: widget.onTap,
        child: Container(
          height: screenWidth * _styles.bottomSheetButtonSizeFactor,
          width: screenWidth * _styles.bottomSheetButtonSizeFactor,
          decoration: BoxDecoration(
            borderRadius: _styles.bottomSheetButtonBorderRadius,
          ),
          padding: EdgeInsets.all(_styles.bottomSheetButtonPaddingAll),
          child: Image.asset(
            widget.imageName,
            fit: BoxFit.fitWidth,
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
        ),
      ),
    );
  }

  Widget title() {
    return Container(
      width: MediaQuery.of(context).size.width * _styles.titleWidthFactor,
      child: Padding(
        padding: _styles.titlePaddingVertical,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).primaryTextTheme.headlineLarge?.copyWith(
                  fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                  fontSize:
                      (Theme.of(context).primaryTextTheme.headlineLarge?.fontSize ?? 22) -
                          2),
            ),
          ],
        ),
      ),
    );
  }
}
