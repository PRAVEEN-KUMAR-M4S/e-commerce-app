import 'package:flutter/material.dart';
import 'package:grocery_app/utils/constants/color.dart';

class EAppCircularWidget extends StatelessWidget {
  final double? height;
  final double? width;
  final double radius;
  final Widget? child;
  final double padding;
  final Color backgroundColor;
  const EAppCircularWidget({
    super.key,
    this.height = 400,
    this.width = 400,
    this.radius = 400,
    this.child,
    this.padding = 0,
    this.backgroundColor = EAppColor.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius), color: backgroundColor),
      child: child,
    );
  }
}
