import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/marketplace_models.dart';
import 'fruit_visual.dart';

class LowStockTile extends StatelessWidget {
  const LowStockTile({super.key, required this.product});

  final FruitProduct product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.warning_amber_rounded,
          color: product.stockKg <= 5 ? Colors.red : const Color(0xFFF59E0B),
        ),
        title: Text(product.name),
        subtitle: Text('${product.freshness} dari ${product.origin}'),
        trailing: Text(
          '${compactQuantity(product.stockKg)} kg',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}

class StockCard extends StatelessWidget {
  const StockCard({
    super.key,
    required this.product,
    required this.onMinus,
    required this.onPlus,
  });

  final FruitProduct product;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            FruitVisual(product: product, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    product.vendorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(8),
                    value: (product.stockKg / 30).clamp(0, 1),
                    backgroundColor: const Color(0xFFE5E7EB),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Text(
                  '${compactQuantity(product.stockKg)} kg',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.outlined(
                      tooltip: 'Kurangi stok',
                      onPressed: onMinus,
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      tooltip: 'Tambah stok',
                      onPressed: onPlus,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
