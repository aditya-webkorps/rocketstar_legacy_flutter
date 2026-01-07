import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/widgets/buttons/buttons_styles.dart';
import 'package:flutter/material.dart';

class ButtonWithBorder extends StatefulWidget {
  final TextStyle? titleStyle;
  final String title;
  final Function()? onTap;

  ButtonWithBorder({
    required this.title,
    this.onTap,
    this.titleStyle,
  });

  @override
  _ButtonWithBorderState createState() => _ButtonWithBorderState();
}

class _ButtonWithBorderState extends State<ButtonWithBorder> {
  final ButtonStyles styles = ButtonStyles();
  
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: styles.buttonVerticalMargin,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Theme.of(context).primaryColor),
          padding: styles.buttonPadding,
          shape: styles.border,
        ),
        onPressed: widget.onTap,
        child: Text(
          widget.title,
          style: widget.titleStyle ??
              Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).primaryColor,
                  ),
        ),
      ),
    );
  }
}
