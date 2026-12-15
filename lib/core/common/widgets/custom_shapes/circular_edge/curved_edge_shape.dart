import 'package:flutter/material.dart';
import 'package:grocery_app/core/common/widgets/custom_shapes/circular_edge/curved_edge.dart';

class EAppCurvedEdgeShape extends StatelessWidget {
  final Widget? child;
  const EAppCurvedEdgeShape({
    super.key,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(clipper: EAppCustomCurvedEdge(), child: child);
  }
}
