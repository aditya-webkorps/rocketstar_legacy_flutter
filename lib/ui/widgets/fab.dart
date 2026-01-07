import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/ui/widgets/fab_styles.dart';
import 'package:flutter/material.dart';

class AddButton extends StatelessWidget {
  final Function? onPressed;
  AddButton({this.onPressed});

  @override
  Widget build(BuildContext context) {
    final FabStyles _styles = FabStyles();
    return Container(
      height: _styles.buttonSize,
      width: _styles.buttonSize,
      decoration: BoxDecoration(
        color: onPressed == null
            ? Theme.of(context).colorScheme.secondary
            : Theme.of(context).scaffoldBackgroundColor,
        gradient: onPressed != null ? AppThemes.horizontalGradient : null,
        borderRadius: _styles.buttonBorderRadius,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context)
                .secondaryHeaderColor
                .withOpacity(AppThemes.OPACITY_MIDDLE),
            offset: _styles.shadowOffset,
            blurRadius: _styles.shadowBlurRadius,
          )
        ],
      ),
      child: Container(
        constraints: BoxConstraints.expand(),
        child: FittedBox(
          child: RawMaterialButton(
            shape: CircleBorder(),
            child: Padding(
              padding: _styles.iconPaddingAll,
              child: Image.asset(
                AppImages.addGradient,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
            onPressed: onPressed != null ? () => onPressed!() : null,
          ),
        ),
      ),
    );
  }
}
