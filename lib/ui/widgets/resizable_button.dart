import 'package:boldcast_v3/base/base.dart';
import 'package:flutter/material.dart';

class ResizableButton extends StatelessWidget {
  final void Function()? onPressed;
  final Widget child;
  final EdgeInsets? padding;
  final Color? color;
  final Alignment? alignment;
  final bool hasBorder;

  const ResizableButton({
    Key? key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.color,
    this.alignment,
    this.hasBorder = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minWidth: MediaQuery.of(context).size.width * 0.4,
        maxWidth: MediaQuery.of(context).size.width * 0.75,
        minHeight: 35,
        maxHeight: 70,
      ),
      alignment: alignment,
      child: MaterialButton(
        elevation: 0,
        onPressed: onPressed,
        child: child,
        color: color ?? Theme.of(context).primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
          side: BorderSide(
            width: hasBorder ? 1.2 : 0,
            color:
                hasBorder ? Theme.of(context).primaryColor : Colors.transparent,
          ),
        ),
        disabledColor: Theme.of(context).disabledColor,
        padding: padding ??
            EdgeInsets.symmetric(horizontal: 20).add(
              EdgeInsets.symmetric(
                vertical: DynamicSize.size(
                  screenWidth: MediaQuery.of(context).size.width,
                  size: 10,
                ),
              ),
            ),
      ),
    );
  }
}
