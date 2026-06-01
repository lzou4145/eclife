import 'package:flutter/material.dart';

class TS extends TextStyle {
  double fontSize = 14;
  Color color;
  FontWeight fontWeight;
  double? height;

  TS(this.fontSize,
    this.color, {
        this.fontWeight = FontWeight.normal,
        this.height
      }): super(fontSize: fontSize, color: color, height: height);
}