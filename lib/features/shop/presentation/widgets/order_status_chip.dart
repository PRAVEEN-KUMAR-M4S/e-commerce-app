import 'package:flutter/material.dart';

import '../../../../utils/constants/color.dart';

/// Small colored label for an order status.
class EAppOrderStatusChip extends StatelessWidget {
  const EAppOrderStatusChip({super.key, required this.status});

  final String status;

  String get _label {
    switch (status) {
      case 'pending':
        return 'Pending payment';
      case 'paid':
        return 'Paid';
      default:
        return status;
    }
  }

  Color get _color {
    switch (status) {
      case 'pending':
        return EAppColor.warning;
      case 'paid':
        return EAppColor.success;
      default:
        return EAppColor.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        _label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
