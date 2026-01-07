import 'package:boldcast_v3/base/dynamic_size.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart'
    show
        EdgeInsets,
        RoundedRectangleBorder,
        BorderRadius,
        Container,
        Colors,
        Divider,
        MediaQuery;

class SignUpStyles {
  final double backgroundHeightFactor = 0.3;
  final EdgeInsets topContentPadding = EdgeInsets.symmetric(vertical: 15);
  final EdgeInsets pageContentPadding =
      EdgeInsets.symmetric(vertical: 15, horizontal: 20);
  final EdgeInsets termsAndConditionErrorPadding =
      EdgeInsets.symmetric(horizontal: 16);
  final RoundedRectangleBorder buttonBorder =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
  get separator => MediaQuery.of(GlobalContext.context).size.height >
          DynamicSize.initalHeight
      ? const Divider(color: Colors.transparent)
      : Container(width: 0, height: 0);

  Divider divider = const Divider(color: Colors.transparent);
}
