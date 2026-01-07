import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/keys.dart';
import 'package:flutter/material.dart'
    show EdgeInsets, Container, Colors, Divider, MediaQuery;

class LoginStyles {
  final double backgroundHeightFactor = 0.3;
  final EdgeInsets topContentPadding = EdgeInsets.symmetric(vertical: 15);
  final EdgeInsets pageContentPadding =
      EdgeInsets.symmetric(vertical: 15, horizontal: 20);
  get separator => MediaQuery.of(GlobalContext.context).size.height >
          DynamicSize.initalHeight
      ? const Divider(color: Colors.transparent)
      : Container(width: 0, height: 0);
}
