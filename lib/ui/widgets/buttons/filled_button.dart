import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/widgets/buttons/buttons_styles.dart';
import 'package:flutter/material.dart';

class FilledButton extends StatefulWidget {
  final TextStyle? titleStyle;
  final String title;
  final Function()? onTap;

  FilledButton({
    required this.title,
    this.onTap,
    this.titleStyle,
  });

  @override
  _FilledButtonState createState() => _FilledButtonState();
}

class _FilledButtonState extends State<FilledButton> {
  final ButtonStyles styles = ButtonStyles();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      margin: styles.buttonVerticalMargin,
      child: TextButton(
        onPressed: widget.onTap,
        style: TextButton.styleFrom(
          padding: styles.buttonPadding,
          backgroundColor: Theme.of(context).primaryColor,
          disabledBackgroundColor: Theme.of(context).colorScheme.secondary,
          shape: styles.border,
        ),
        child: Text(
          widget.title,
          style: widget.titleStyle ??
              Theme.of(context).primaryTextTheme.titleLarge?.copyWith(
                    fontWeight: AppThemes.FONTWEIGHT_REGULAR,
                    color: Theme.of(context).scaffoldBackgroundColor,
                  ),
        ),
      ),
    );
  }
}
