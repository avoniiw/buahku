import 'package:flutter/material.dart';

import '../models/marketplace_models.dart';

class FruitVisual extends StatelessWidget {
  const FruitVisual({super.key, required this.product, required this.size});

  final FruitProduct product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(width: size, height: size, child: _fallback()),
    );
  }

  Widget _fallback() {
    final color = Color(product.colorValue);
    return Container(
      color: color.withValues(alpha: 0.16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.56,
            height: size * 0.56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.92),
              shape: BoxShape.circle,
            ),
          ),
          Positioned(
            top: size * 0.18,
            right: size * 0.22,
            child: Icon(
              Icons.eco,
              color: const Color(0xFF166534),
              size: size * 0.22,
            ),
          ),
          Positioned(
            bottom: size * 0.18,
            child: Icon(
              Icons.local_florist,
              color: Colors.white,
              size: size * 0.28,
            ),
          ),
        ],
      ),
    );
  }
}
