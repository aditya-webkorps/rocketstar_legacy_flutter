import 'package:boldcast_v3/base/base.dart';
import 'package:boldcast_v3/base/dynamic_size.dart';
import 'package:flutter/material.dart'
    show EdgeInsets, MediaQuery, Colors, Divider, Container;

class ForgotPasswordStyles {
  final double backgroundHeightFactor = 0.3;
  final EdgeInsets pageContentPadding =
      EdgeInsets.symmetric(vertical: 15, horizontal: 20);
  final EdgeInsets fieldTitlePadding = EdgeInsets.symmetric(vertical: 20);
  get separator => MediaQuery.of(GlobalContext.context).size.height >
          DynamicSize.initalHeight
      ? const Divider(color: Colors.transparent)
      : Container(width: 0, height: 0);
}
