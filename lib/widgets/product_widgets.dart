import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/marketplace_models.dart';
import 'common_widgets.dart';
import 'fruit_visual.dart';

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.onAdd,
    required this.onOpen,
  });

  final List<FruitProduct> products;
  final ValueChanged<FruitProduct> onAdd;
  final ValueChanged<FruitProduct> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 760) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 210,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) => ProductCard(
              product: products[index],
              onAdd: () => onAdd(products[index]),
              onOpen: () => onOpen(products[index]),
            ),
          );
        }

        return Column(
          children: products
              .map(
                (product) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProductCard(
                    product: product,
                    onAdd: () => onAdd(product),
                    onOpen: () => onOpen(product),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onOpen,
  });

  final FruitProduct product;
  final VoidCallback onAdd;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FruitVisual(product: product, size: 96),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Tambah ke keranjang',
                          onPressed: product.isAvailable ? onAdd : null,
                          icon: const Icon(Icons.add_shopping_cart),
                        ),
                      ],
                    ),
                    Text(
                      product.vendorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        TagChip(label: product.freshness),
                        TagChip(
                          label: '${compactQuantity(product.stockKg)} kg',
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${rupiah(product.price)} / ${product.unit}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1F7A3B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductDetailSheet extends StatefulWidget {
  const ProductDetailSheet({
    super.key,
    required this.product,
    required this.onAdd,
    this.onCheckout,
  });

  final FruitProduct product;
  final void Function(FruitProduct product, double quantity) onAdd;
  final void Function(FruitProduct product, double quantity)? onCheckout;

  @override
  State<ProductDetailSheet> createState() => _ProductDetailSheetState();
}

class _ProductDetailSheetState extends State<ProductDetailSheet> {
  double _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FruitVisual(product: product, size: 108),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(product.vendorName),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: product.tags
                            .map((tag) => TagChip(label: tag))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            InfoGrid(
              items: [
                InfoItem(
                  icon: Icons.payments_outlined,
                  label: 'Harga',
                  value: '${rupiah(product.price)} / ${product.unit}',
                ),
                InfoItem(
                  icon: Icons.inventory_outlined,
                  label: 'Stok',
                  value: '${compactQuantity(product.stockKg)} kg',
                ),
                InfoItem(
                  icon: Icons.verified_outlined,
                  label: 'Kualitas',
                  value: product.freshness,
                ),
                InfoItem(
                  icon: Icons.place_outlined,
                  label: 'Asal',
                  value: product.origin,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(product.description),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: QuantityStepper(
                    quantity: _quantity,
                    onMinus: () {
                      setState(() {
                        _quantity = (_quantity - 0.5).clamp(0.5, 99);
                      });
                    },
                    onPlus: () {
                      setState(() {
                        _quantity = (_quantity + 0.5).clamp(
                          0.5,
                          product.stockKg,
                        );
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: product.isAvailable
                        ? () {
                            Navigator.of(context).pop();
                            widget.onAdd(product, _quantity);
                          }
                        : null,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Tambah'),
                  ),
                ),
                if (widget.onCheckout != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: product.isAvailable
                          ? () {
                              Navigator.of(context).pop();
                              widget.onCheckout!(product, _quantity);
                            }
                          : null,
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text('Checkout'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
