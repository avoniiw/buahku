import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.isSeller});

  final bool isSeller;

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final user = context.watch<AuthProvider>().user;
    final vendor = isSeller ? market.vendorForSeller(user) : null;
    final orders = isSeller
        ? market.ordersForSeller(user)
        : market.ordersForCustomer(user);
    if (orders.isEmpty) {
      return const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message: 'Pesanan yang dibuat konsumen akan tampil di sini.',
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SectionHeader(
          title: isSeller ? 'Pesanan masuk' : 'Riwayat pesanan',
          actionLabel: '${orders.length} order',
        ),
        const SizedBox(height: 10),
        ...orders.map(
          (order) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OrderCard(
              order: order,
              isSeller: isSeller,
              vendorId: vendor?.id,
              vendorName: vendor?.name,
              onConfirm: isSeller && order.canBeConfirmed
                  ? () =>
                        context.read<MarketplaceProvider>().confirmOrder(order)
                  : null,
              onDelete: () => _confirmDelete(context, order),
              onRate: isSeller ? null : () => _openRatingSheet(context, order),
              hasRating: !isSeller && market.hasReviewForOrder(order),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus riwayat pesanan?'),
        content: Text('Pesanan ${order.id} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<MarketplaceProvider>().deleteOrder(order);
  }

  void _openRatingSheet(BuildContext context, order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RatingSheet(order: order),
    );
  }
}

class RatingSheet extends StatefulWidget {
  const RatingSheet({super.key, required this.order});

  final dynamic order;

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  final _commentController = TextEditingController();
  late String _vendorId;
  int _rating = 5;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _vendorId = _vendorOptions.first.$1;
    WidgetsBinding.instance.addPostFrameCallback((_) => _fillExistingReview());
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  List<(String, String)> get _vendorOptions {
    final values = <String, String>{};
    for (final item in widget.order.items) {
      if (item.vendorId.trim().isNotEmpty) {
        values[item.vendorId] = item.vendorName;
      }
    }
    return values.entries.map((entry) => (entry.key, entry.value)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final options = _vendorOptions;
    final existingReview = context
        .watch<MarketplaceProvider>()
        .reviewForOrderVendor(orderId: widget.order.id, vendorId: _vendorId);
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              existingReview == null ? 'Beri rating toko' : 'Edit rating toko',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            if (options.length > 1)
              DropdownButtonFormField<String>(
                initialValue: _vendorId,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.storefront_outlined),
                  labelText: 'Pilih toko',
                ),
                items: options
                    .map(
                      (option) => DropdownMenuItem(
                        value: option.$1,
                        child: Text(option.$2),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _vendorId = value);
                  _fillExistingReview();
                },
              )
            else
              Text(
                options.first.$2,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final value = index + 1;
                return IconButton(
                  tooltip: '$value bintang',
                  onPressed: () => setState(() => _rating = value),
                  icon: Icon(
                    value <= _rating ? Icons.star : Icons.star_border,
                    color: const Color(0xFFF59E0B),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commentController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.notes_outlined),
                labelText: 'Komentar',
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.star_outline),
              label: Text(
                existingReview == null ? 'Simpan Rating' : 'Update Rating',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fillExistingReview() {
    final review = context.read<MarketplaceProvider>().reviewForOrderVendor(
      orderId: widget.order.id,
      vendorId: _vendorId,
    );
    if (!mounted) return;
    setState(() {
      _rating = review?.rating ?? 5;
      _commentController.text = review?.comment ?? '';
    });
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>().user;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<MarketplaceProvider>().rateVendor(
        order: widget.order,
        vendorId: _vendorId,
        customerName: auth?.name ?? widget.order.customerName,
        rating: _rating,
        comment: _commentController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Rating tersimpan.')));
    } on MarketplaceException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
