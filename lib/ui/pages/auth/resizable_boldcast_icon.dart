import 'package:flutter/material.dart';
import 'package:boldcast_v3/base/images.dart';

class ResizableBoldcastIcon extends StatelessWidget {
  const ResizableBoldcastIcon({Key? key}) : super(key: key);
  final double _maxWidthFactor = 0.5;
  final double _minWidthFactor = 0.4;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).orientation == Orientation.portrait
          ? MediaQuery.of(context).size.width * _maxWidthFactor
          : MediaQuery.of(context).size.width * _minWidthFactor,
      child: Image.asset(AppImages.boldcastLogoBlack),
    );
  }
}
