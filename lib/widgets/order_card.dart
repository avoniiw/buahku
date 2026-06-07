import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/marketplace_models.dart';
import 'common_widgets.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.isSeller,
    this.vendorId,
    this.vendorName,
    this.onConfirm,
    this.onDelete,
    this.onRate,
    this.hasRating = false,
  });

  final BuahOrder order;
  final bool isSeller;
  final String? vendorId;
  final String? vendorName;
  final VoidCallback? onConfirm;
  final VoidCallback? onDelete;
  final VoidCallback? onRate;
  final bool hasRating;

  @override
  Widget build(BuildContext context) {
    final visibleItems = _visibleItems;
    final storeNames = visibleItems
        .map((item) => item.vendorName)
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .join(', ');
    final displayTotal = visibleItems.fold<int>(
      0,
      (total, item) => total + item.total,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.id,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      Text(
                        isSeller
                            ? '${order.customerName} - ${order.phone}'
                            : order.status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusPill(status: order.status),
              ],
            ),
            const Divider(height: 22),
            if (storeNames.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Toko: $storeNames',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                const Icon(Icons.payments_outlined, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pembayaran: ${order.paymentMethod}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...visibleItems.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.name} x ${compactQuantity(item.quantity)} ${item.unit}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(rupiah(item.total)),
                      ],
                    ),
                    if (!isSeller)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.vendorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    order.address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  rupiah(isSeller ? displayTotal : order.total),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            if (isSeller && order.canBeConfirmed && onConfirm != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(Icons.task_alt_outlined),
                  label: const Text('Konfirmasi Pesanan'),
                ),
              ),
            ],
            if (!isSeller && onRate != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onRate,
                  icon: Icon(
                    hasRating ? Icons.edit_outlined : Icons.star_outline,
                  ),
                  label: Text(
                    hasRating ? 'Edit Rating Toko' : 'Beri Rating Toko',
                  ),
                ),
              ),
            ],
            if (onDelete != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus Riwayat'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<OrderItem> get _visibleItems {
    if (vendorId == null && vendorName == null) return order.items;
    final items = order.items
        .where(
          (item) =>
              (vendorId != null && item.vendorId == vendorId) ||
              (vendorName != null && item.vendorName == vendorName),
        )
        .toList();
    return items.isEmpty ? order.items : items;
  }
}
