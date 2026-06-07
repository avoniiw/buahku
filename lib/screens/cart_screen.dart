import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/marketplace_models.dart';
import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/fruit_visual.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController(
    text: 'Jl. Veteran, Indramayu',
  );
  final _noteController = TextEditingController(
    text: 'Pilihkan buah yang segar dan matang sedang.',
  );
  String _paymentMethod = 'COD';
  String? _lastUserSignature;
  bool _isSubmitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<AuthProvider>().user;
    if (user == null) return;

    final signature = '${user.email}|${user.name}|${user.phone}';
    if (signature == _lastUserSignature) return;

    _lastUserSignature = signature;
    if (_nameController.text.trim().isEmpty ||
        _nameController.text.trim() != user.name.trim()) {
      _nameController.text = user.name;
    }
    if (user.phone.trim().isNotEmpty &&
        _phoneController.text.trim() != user.phone.trim()) {
      _phoneController.text = user.phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final vendorNames = market.cartEntries
        .map((entry) => entry.product.vendorName)
        .where((name) => name.trim().isNotEmpty)
        .toSet()
        .join(', ');
    if (market.cartEntries.isEmpty) {
      return const EmptyState(
        icon: Icons.shopping_basket_outlined,
        title: 'Keranjang kosong',
        message: 'Tambahkan buah segar dari pedagang lokal terlebih dahulu.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SectionHeader(
          title: _nameController.text.trim().isEmpty
              ? 'Keranjang'
              : 'Keranjang ${_nameController.text.trim()}',
          actionLabel: 'Checkout',
        ),
        const SizedBox(height: 10),
        if (vendorNames.isNotEmpty) ...[
          StoreSummaryCard(storeNames: vendorNames),
          const SizedBox(height: 10),
        ],
        ...market.cartEntries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CartItemCard(
              product: entry.product,
              quantity: entry.quantity,
              onIncrease: () => market.changeQuantity(entry.product, 0.5),
              onDecrease: () => market.changeQuantity(entry.product, -0.5),
              onRemove: () => market.removeFromCart(entry.product),
            ),
          ),
        ),
        const SizedBox(height: 12),
        CheckoutForm(
          nameController: _nameController,
          phoneController: _phoneController,
          addressController: _addressController,
          noteController: _noteController,
        ),
        const SizedBox(height: 12),
        PaymentSummary(
          subtotal: market.cartSubtotal,
          serviceFee: market.serviceFee,
          deliveryFee: market.deliveryFee,
        ),
        const SizedBox(height: 12),
        PaymentMethodCard(
          selectedMethod: _paymentMethod,
          onChanged: (value) => setState(() => _paymentMethod = value),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _isSubmitting ? null : () => _placeOrder(context),
          icon: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_outline),
          label: Text(_isSubmitting ? 'Memproses...' : 'Buat Pesanan'),
        ),
      ],
    );
  }

  Future<void> _placeOrder(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      final checkoutName = _nameController.text.trim();
      final checkoutPhone = _phoneController.text.trim();
      final order = await context.read<MarketplaceProvider>().placeOrder(
        customerName: checkoutName,
        phone: checkoutPhone,
        address: _addressController.text,
        note: _noteController.text,
        paymentMethod: _paymentMethod,
      );
      if (user != null &&
          !user.isSeller &&
          checkoutPhone.isNotEmpty &&
          user.phone.trim() != checkoutPhone) {
        await auth.updateProfile(
          name: checkoutName.isEmpty ? user.name : checkoutName,
          phone: checkoutPhone,
        );
      }
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Pesanan ${order.id} berhasil dibuat.')),
        );
    } on MarketplaceException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class PaymentMethodCard extends StatelessWidget {
  const PaymentMethodCard({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  final String selectedMethod;
  final ValueChanged<String> onChanged;

  static const methods = [
    ('COD', Icons.payments_outlined, 'Bayar saat pesanan diterima'),
    ('Transfer Bank', Icons.account_balance_outlined, 'Transfer manual'),
    ('E-Wallet', Icons.account_balance_wallet_outlined, 'Dana, OVO, GoPay'),
    ('QRIS', Icons.qr_code_2_outlined, 'Scan QR pedagang'),
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Metode pembayaran',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            ...methods.map(
              (method) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => onChanged(method.$1),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selectedMethod == method.$1
                            ? const Color(0xFF1F7A3B)
                            : const Color(0xFFE3E8DF),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(method.$2),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method.$1,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                method.$3,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          selectedMethod == method.$1
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: selectedMethod == method.$1
                              ? const Color(0xFF1F7A3B)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.product,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  final FruitProduct product;
  final double quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            FruitVisual(product: product, size: 74),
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
                    '${rupiah(product.price)} / ${product.unit}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    product.vendorName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  QuantityStepper(
                    quantity: quantity,
                    onMinus: onDecrease,
                    onPlus: onIncrease,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Hapus',
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
                Text(
                  rupiah((product.price * quantity).round()),
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StoreSummaryCard extends StatelessWidget {
  const StoreSummaryCard({super.key, required this.storeNames});

  final String storeNames;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.storefront_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Pesanan akan masuk ke: $storeNames',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutForm extends StatelessWidget {
  const CheckoutForm({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.noteController,
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController noteController;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Alamat pengiriman',
          actionLabel: 'Indramayu',
        ),
        const SizedBox(height: 10),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_outline),
            labelText: 'Nama penerima',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.phone_outlined),
            labelText: 'Nomor HP',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: addressController,
          minLines: 2,
          maxLines: 3,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.home_outlined),
            labelText: 'Alamat lengkap',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: noteController,
          minLines: 2,
          maxLines: 3,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.notes_outlined),
            labelText: 'Catatan untuk pedagang',
          ),
        ),
      ],
    );
  }
}

class PaymentSummary extends StatelessWidget {
  const PaymentSummary({
    super.key,
    required this.subtotal,
    required this.serviceFee,
    required this.deliveryFee,
  });

  final int subtotal;
  final int serviceFee;
  final int deliveryFee;

  @override
  Widget build(BuildContext context) {
    final total = subtotal + serviceFee + deliveryFee;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            SummaryRow(label: 'Subtotal buah', value: rupiah(subtotal)),
            SummaryRow(label: 'Biaya layanan', value: rupiah(serviceFee)),
            SummaryRow(label: 'Ongkir lokal', value: rupiah(deliveryFee)),
            const Divider(height: 22),
            SummaryRow(
              label: 'Total bayar',
              value: rupiah(total),
              isStrong: true,
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.isStrong = false,
  });

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final style = isStrong
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            color: const Color(0xFF1F7A3B),
          )
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
