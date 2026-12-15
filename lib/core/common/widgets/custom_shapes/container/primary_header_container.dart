import 'package:flutter/material.dart';
import 'package:grocery_app/core/common/widgets/custom_shapes/circular_edge/curved_edge_shape.dart';
import 'package:grocery_app/core/common/widgets/custom_shapes/container/circular_container_widget.dart';
import 'package:grocery_app/utils/constants/color.dart';

class EAppCurvedHeader extends StatelessWidget {
  final Widget child;
  const EAppCurvedHeader({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return EAppCurvedEdgeShape(
      child: Container(
        color: EAppColor.primary,
        child: SizedBox(
          height: 300,
          child: Stack(
            children: [
              Positioned(
                top: -150,
                right: -250,
                child: EAppCircularWidget(
                  backgroundColor: EAppColor.white.withOpacity(0.1),
                ),
              ),
              Positioned(
                top: 100,
                right: -300,
                child: EAppCircularWidget(
                  backgroundColor: EAppColor.white.withOpacity(0.1),
                ),
              ),
              child
            ],
          ),
        ),
      ),
    );
  }
}
