import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/stock_widgets.dart';

class SellerStockScreen extends StatelessWidget {
  const SellerStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketplaceProvider>();
    final user = context.watch<AuthProvider>().user;
    final products = market.productsForSeller(user);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionHeader(
                title: 'Kelola stok buah',
                actionLabel: 'Harian',
              ),
            ),
            FilledButton.icon(
              onPressed: () => _openAddProductSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (products.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Belum ada produk di lapak ini',
            message:
                'Produk pedagang baru belum tersedia di database. Tambahkan produk dari backend agar tampil di sini.',
          )
        else
          ...products.map(
            (product) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: StockCard(
                product: product,
                onMinus: () => context.read<MarketplaceProvider>().adjustStock(
                  product,
                  -1,
                ),
                onPlus: () =>
                    context.read<MarketplaceProvider>().adjustStock(product, 1),
              ),
            ),
          ),
      ],
    );
  }

  void _openAddProductSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddProductSheet(),
    );
  }
}

class AddProductSheet extends StatefulWidget {
  const AddProductSheet({super.key});

  @override
  State<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends State<AddProductSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Buah lokal');
  final _priceController = TextEditingController();
  final _unitController = TextEditingController(text: 'kg');
  final _stockController = TextEditingController();
  final _freshnessController = TextEditingController(text: 'Segar hari ini');
  final _originController = TextEditingController(text: 'Indramayu');
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _priceController.dispose();
    _unitController.dispose();
    _stockController.dispose();
    _freshnessController.dispose();
    _originController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Tambah buah',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.spa_outlined),
                    labelText: 'Nama buah',
                  ),
                  validator: _required,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _categoryController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined),
                    labelText: 'Kategori',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.payments_outlined),
                          labelText: 'Harga',
                        ),
                        validator: _positiveNumber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 110,
                      child: TextFormField(
                        controller: _unitController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Satuan'),
                        validator: _required,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _stockController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                    labelText: 'Stok awal',
                  ),
                  validator: _nonNegativeNumber,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _freshnessController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.verified_outlined),
                    labelText: 'Kondisi/kesegaran',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _originController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.place_outlined),
                    labelText: 'Asal buah',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _tagsController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.sell_outlined),
                    labelText: 'Tag, pisahkan koma',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.notes_outlined),
                    labelText: 'Deskripsi',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Simpan Buah'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();
      await context.read<MarketplaceProvider>().addSellerProduct(
        user: context.read<AuthProvider>().user,
        name: _nameController.text,
        category: _categoryController.text,
        price: int.parse(_priceController.text),
        unit: _unitController.text,
        stockKg: double.parse(_stockController.text),
        freshness: _freshnessController.text,
        origin: _originController.text,
        description: _descriptionController.text,
        tags: tags,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Buah berhasil disimpan.')),
        );
    } on MarketplaceException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Wajib diisi' : null;
  }

  String? _positiveNumber(String? value) {
    final parsed = int.tryParse(value ?? '');
    return parsed == null || parsed <= 0 ? 'Harus lebih dari 0' : null;
  }

  String? _nonNegativeNumber(String? value) {
    final parsed = double.tryParse(value ?? '');
    return parsed == null || parsed < 0 ? 'Tidak boleh minus' : null;
  }
}
