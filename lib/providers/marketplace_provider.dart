import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/buah_api.dart';
import '../data/fcm_service.dart';
import '../data/realtime_service.dart';
import '../data/seed_data.dart';
import '../models/app_user.dart';
import '../models/marketplace_models.dart';
import '../models/realtime_notification.dart';

enum AppMode { customer, seller }

class CartEntry {
  const CartEntry({required this.product, required this.quantity});

  final FruitProduct product;
  final double quantity;
}

class MarketplaceProvider extends ChangeNotifier {
  MarketplaceProvider({BuahApi? api, bool loadRemote = true})
    : _api = api ?? BuahApi(),
      _fcm = FcmService(api: api ?? BuahApi()),
      _realtime = RealtimeService(api: api ?? BuahApi()) {
    if (loadRemote) {
      loadMarketplace(showLoading: true);
    }
  }

  final BuahApi _api;
  final FcmService _fcm;
  final RealtimeService _realtime;
  Timer? _autoSyncTimer;

  AppMode _mode = AppMode.customer;
  int _selectedIndex = 0;
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isUsingRemote = false;
  String _notice = 'Menyiapkan data lokal. Data MySQL akan disinkronkan.';
  String _realtimeNotice = 'Realtime belum aktif.';

  List<FruitProduct> _products = List<FruitProduct>.from(seedProducts);
  List<Vendor> _vendors = List<Vendor>.from(seedVendors);
  List<BuahOrder> _orders = List<BuahOrder>.from(seedOrders);
  List<VendorReview> _reviews = const [];
  final List<RealtimeNotification> _notifications = [];
  final Map<String, double> _cart = {};

  AppMode get mode => _mode;
  int get selectedIndex => _selectedIndex;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isUsingRemote => _isUsingRemote;
  String get notice => _notice;
  String get realtimeNotice => _realtimeNotice;
  List<FruitProduct> get products => List.unmodifiable(_products);
  List<Vendor> get vendors => List.unmodifiable(_vendors);
  List<BuahOrder> get orders => List.unmodifiable(_orders);
  List<VendorReview> get reviews => List.unmodifiable(_reviews);
  List<RealtimeNotification> get notifications =>
      List.unmodifiable(_notifications);

  Vendor vendorForSeller(AppUser? user) {
    if (user == null || !user.isSeller) {
      return _vendors.isNotEmpty ? _vendors.first : seedVendors.first;
    }

    final vendorId = _vendorIdForUser(user);
    final matchedById = _vendors.where((vendor) => vendor.id == vendorId);
    if (matchedById.isNotEmpty) {
      return matchedById.first;
    }

    final identity = '${user.name} ${user.email}'.toLowerCase();
    final matchedByName = _vendors.where((vendor) {
      final name = vendor.name.toLowerCase();
      return identity.contains(_keyword(name)) ||
          name.contains(user.name.toLowerCase());
    });
    if (matchedByName.isNotEmpty) {
      return matchedByName.first;
    }

    return Vendor(
      id: vendorId,
      name: user.name.trim().isEmpty ? 'Lapak BuahKu' : 'Lapak ${user.name}',
      market: 'Indramayu',
      rating: 0,
      ratingCount: 0,
      distanceKm: 0,
      deliveryEta: '30-45 menit',
      story: 'Lapak pedagang baru BuahKu.',
      phone: user.phone,
    );
  }

  List<FruitProduct> productsForSeller(AppUser? user) {
    final vendor = vendorForSeller(user);
    return _products
        .where(
          (product) =>
              product.vendorId == vendor.id ||
              product.vendorName == vendor.name,
        )
        .toList();
  }

  List<BuahOrder> ordersForSeller(AppUser? user) {
    final vendor = vendorForSeller(user);
    return _orders
        .where(
          (order) => order.items.any(
            (item) =>
                item.vendorId == vendor.id || item.vendorName == vendor.name,
          ),
        )
        .toList();
  }

  List<BuahOrder> ordersForCustomer(AppUser? user) {
    if (user == null || user.isSeller) return const [];

    final userName = _normalizeIdentity(user.name);
    final userPhone = _normalizePhone(user.phone);
    return _orders.where((order) {
      final orderName = _normalizeIdentity(order.customerName);
      final orderPhone = _normalizePhone(order.phone);
      final matchesName = userName.isNotEmpty && orderName == userName;
      final matchesPhone = userPhone.isNotEmpty && orderPhone == userPhone;
      return matchesName || matchesPhone;
    }).toList();
  }

  List<FruitProduct> productsForVendor(Vendor vendor) {
    return _products
        .where(
          (product) =>
              product.vendorId == vendor.id ||
              product.vendorName == vendor.name,
        )
        .toList();
  }

  List<VendorReview> reviewsForVendor(String vendorId) {
    return _reviews.where((review) => review.vendorId == vendorId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  VendorReview? reviewForOrderVendor({
    required String orderId,
    required String vendorId,
  }) {
    final matched = _reviews.where(
      (review) => review.orderId == orderId && review.vendorId == vendorId,
    );
    return matched.isEmpty ? null : matched.first;
  }

  bool hasReviewForOrder(BuahOrder order) {
    return order.items.any(
      (item) =>
          reviewForOrderVendor(orderId: order.id, vendorId: item.vendorId) !=
          null,
    );
  }

  List<Vendor> get filteredVendors {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_vendors);

    return _vendors.where((vendor) {
      final products = productsForVendor(vendor);
      return vendor.name.toLowerCase().contains(query) ||
          vendor.market.toLowerCase().contains(query) ||
          vendor.story.toLowerCase().contains(query) ||
          products.any(
            (product) =>
                product.name.toLowerCase().contains(query) ||
                product.category.toLowerCase().contains(query) ||
                product.origin.toLowerCase().contains(query),
          );
    }).toList();
  }

  List<String> get categories {
    final values = _products.map((product) => product.category).toSet().toList()
      ..sort();
    return ['Semua', ...values];
  }

  List<FruitProduct> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    return _products.where((product) {
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.vendorName.toLowerCase().contains(query) ||
          product.origin.toLowerCase().contains(query) ||
          product.tags.any((tag) => tag.toLowerCase().contains(query));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<CartEntry> get cartEntries {
    return _cart.entries
        .map((entry) {
          final product = _products.firstWhere(
            (item) => item.id == entry.key,
            orElse: () => seedProducts.first,
          );
          return CartEntry(product: product, quantity: entry.value);
        })
        .where((entry) => entry.quantity > 0)
        .toList();
  }

  int get cartItemCount {
    return _cart.values.fold<double>(0, (total, qty) => total + qty).ceil();
  }

  int get cartSubtotal {
    return cartEntries.fold<int>(
      0,
      (total, entry) => total + (entry.product.price * entry.quantity).round(),
    );
  }

  int get serviceFee => _cart.isEmpty ? 0 : 1500;
  int get deliveryFee => _cart.isEmpty || cartSubtotal >= 100000 ? 0 : 7000;

  void setMode(AppMode mode) {
    _mode = mode;
    _selectedIndex = 0;
    _selectedCategory = 'Semua';
    _searchQuery = '';
    notifyListeners();
  }

  void setSelectedIndex(int index) {
    _selectedIndex = index;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void connectRealtime(AppUser? user) {
    if (user == null) {
      _realtime.disconnect();
      _stopAutoSync();
      _realtimeNotice = 'Realtime belum aktif.';
      notifyListeners();
      return;
    }

    final sellerVendorId = user.isSeller ? vendorForSeller(user).id : null;
    _registerFcm(user: user, sellerVendorId: sellerVendorId);
    _realtime.connect(
      user: user,
      sellerVendorId: sellerVendorId,
      onNotification: (notification) {
        _notifications.insert(0, notification);
        _notice = notification.message;
        _applyRealtimeNotification(notification);
        loadMarketplace();
        notifyListeners();
      },
      onStatus: (message) {
        _realtimeNotice = message;
        notifyListeners();
      },
    );
    _startAutoSync();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  void _applyRealtimeNotification(RealtimeNotification notification) {
    if (notification.orderId.trim().isEmpty ||
        notification.status == null ||
        notification.status!.trim().isEmpty) {
      return;
    }

    _orders = _orders
        .map(
          (order) => order.id == notification.orderId
              ? order.copyWith(status: notification.status)
              : order,
        )
        .toList();
  }

  void _startAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_isLoading) return;
      loadMarketplace();
    });
  }

  void _stopAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
  }

  Future<void> _registerFcm({
    required AppUser user,
    required String? sellerVendorId,
  }) async {
    try {
      await _fcm.registerDevice(user: user, vendorId: sellerVendorId);
    } catch (_) {
      _realtimeNotice = 'Realtime aktif, FCM belum tersambung.';
      notifyListeners();
    }
  }

  Future<void> loadMarketplace({bool showLoading = false}) async {
    if (showLoading) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final snapshot = await _api.loadSnapshot();
      _products = snapshot.products;
      _vendors = snapshot.vendors;
      _orders = snapshot.orders;
      _reviews = snapshot.reviews;
      _isUsingRemote = true;
      _notice =
          'Data real tersinkron dari Laravel/MySQL: ${_products.length} produk, ${_vendors.length} pedagang, ${_orders.length} pesanan. API: ${_api.baseUrl}';
    } catch (error) {
      _isUsingRemote = false;
      _notice =
          'Backend belum aktif, memakai data demo lokal. API: ${_api.baseUrl}. Detail: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String addProductToCart(FruitProduct product, [double quantity = 1]) {
    if (!product.isAvailable) {
      return 'Stok ${product.name} sedang kosong.';
    }

    final current = _cart[product.id] ?? 0;
    _cart[product.id] = (current + quantity).clamp(0, product.stockKg);
    notifyListeners();
    return '${product.name} masuk keranjang.';
  }

  void changeQuantity(FruitProduct product, double delta) {
    final next = ((_cart[product.id] ?? 0) + delta).clamp(0, product.stockKg);
    if (next <= 0) {
      _cart.remove(product.id);
    } else {
      _cart[product.id] = next.toDouble();
    }
    notifyListeners();
  }

  void removeFromCart(FruitProduct product) {
    _cart.remove(product.id);
    notifyListeners();
  }

  Future<BuahOrder> placeOrder({
    required String customerName,
    required String phone,
    required String address,
    required String note,
    required String paymentMethod,
  }) async {
    if (cartEntries.isEmpty) {
      throw const MarketplaceException('Keranjang masih kosong.');
    }
    if (customerName.trim().isEmpty ||
        phone.trim().isEmpty ||
        address.trim().isEmpty) {
      throw const MarketplaceException(
        'Nama, nomor HP, dan alamat wajib diisi.',
      );
    }

    final entries = cartEntries;
    final items = entries
        .map(
          (entry) => OrderItem(
            productId: entry.product.id,
            vendorId: entry.product.vendorId,
            name: entry.product.name,
            vendorName: entry.product.vendorName,
            price: entry.product.price,
            unit: entry.product.unit,
            quantity: entry.quantity,
          ),
        )
        .toList();
    final subtotal = cartSubtotal;
    final currentServiceFee = serviceFee;
    final currentDeliveryFee = deliveryFee;

    final order = BuahOrder(
      id: 'BK-${DateTime.now().millisecondsSinceEpoch}',
      customerName: customerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      note: note.trim(),
      paymentMethod: paymentMethod,
      items: items,
      subtotal: subtotal,
      serviceFee: currentServiceFee,
      deliveryFee: currentDeliveryFee,
      status: 'Menunggu konfirmasi',
      createdAt: DateTime.now(),
    );

    _orders = [order, ..._orders];
    for (final entry in entries) {
      _products = _products
          .map(
            (product) => product.id == entry.product.id
                ? product.copyWith(
                    stockKg: (product.stockKg - entry.quantity).clamp(0, 999),
                  )
                : product,
          )
          .toList();
    }
    _cart.clear();
    _selectedIndex = 2;
    _notice = 'Pesanan ${order.id} dibuat. Sinkronisasi backend berjalan.';
    notifyListeners();
    _syncOrderToBackend(
      localOrder: order,
      customerName: customerName.trim(),
      phone: phone.trim(),
      address: address.trim(),
      note: note.trim(),
      paymentMethod: paymentMethod,
      items: items,
      subtotal: subtotal,
      serviceFee: currentServiceFee,
      deliveryFee: currentDeliveryFee,
    );
    return order;
  }

  Future<void> _syncOrderToBackend({
    required BuahOrder localOrder,
    required String customerName,
    required String phone,
    required String address,
    required String note,
    required String paymentMethod,
    required List<OrderItem> items,
    required int subtotal,
    required int serviceFee,
    required int deliveryFee,
  }) async {
    try {
      final remoteOrder = await _api.createOrder(
        customerName: customerName,
        phone: phone,
        address: address,
        note: note,
        paymentMethod: paymentMethod,
        items: items,
        subtotal: subtotal,
        serviceFee: serviceFee,
        deliveryFee: deliveryFee,
      );
      _orders = _orders
          .map((order) => order.id == localOrder.id ? remoteOrder : order)
          .toList();
      _isUsingRemote = true;
      _notice = 'Pesanan ${remoteOrder.id} tersimpan ke MySQL.';
    } catch (_) {
      _isUsingRemote = false;
      _notice = 'Pesanan tersimpan lokal. Backend belum merespons.';
    }
    notifyListeners();
  }

  Future<void> confirmOrder(BuahOrder order) async {
    const confirmedStatus = 'Dikonfirmasi pedagang';
    _orders = _orders
        .map(
          (item) => item.id == order.id
              ? item.copyWith(status: confirmedStatus)
              : item,
        )
        .toList();
    notifyListeners();

    try {
      final updated = await _api.updateOrderStatus(
        orderId: order.id,
        status: confirmedStatus,
      );
      _orders = _orders
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      _notice = 'Pesanan ${updated.id} sudah dikonfirmasi.';
    } catch (_) {
      _isUsingRemote = false;
      _notice = 'Status pesanan diperbarui lokal. Backend belum merespons.';
    }
    notifyListeners();
  }

  Future<void> deleteOrder(BuahOrder order) async {
    final previousOrders = _orders;
    _orders = _orders.where((item) => item.id != order.id).toList();
    notifyListeners();

    try {
      await _api.deleteOrder(order.id);
      _notice = 'Riwayat pesanan ${order.id} sudah dihapus.';
    } catch (_) {
      _orders = previousOrders;
      _isUsingRemote = false;
      _notice = 'Gagal menghapus pesanan. Backend belum merespons.';
    }
    notifyListeners();
  }

  Future<void> rateVendor({
    required BuahOrder order,
    required String vendorId,
    required String customerName,
    required int rating,
    required String comment,
  }) async {
    if (rating < 1 || rating > 5) {
      throw const MarketplaceException('Rating harus 1 sampai 5.');
    }

    final vendor = _vendors.firstWhere(
      (item) => item.id == vendorId,
      orElse: () => Vendor(
        id: vendorId,
        name: order.items
            .firstWhere((item) => item.vendorId == vendorId)
            .vendorName,
        market: 'Indramayu',
        rating: 0,
        ratingCount: 0,
        distanceKm: 0,
        deliveryEta: '30-45 menit',
        story: '',
        phone: '',
      ),
    );
    final existingReview = reviewForOrderVendor(
      orderId: order.id,
      vendorId: vendorId,
    );
    final nextCount = existingReview == null
        ? vendor.ratingCount + 1
        : vendor.ratingCount;
    final nextRating = existingReview == null
        ? ((vendor.rating * vendor.ratingCount) + rating) / nextCount
        : (((vendor.rating * vendor.ratingCount) - existingReview.rating) +
                  rating) /
              (nextCount == 0 ? 1 : nextCount);
    final localReview = VendorReview(
      id: existingReview?.id ?? 0,
      vendorId: vendorId,
      orderId: order.id,
      customerName: customerName,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );
    _vendors = _vendors
        .map(
          (item) => item.id == vendorId
              ? item.copyWith(rating: nextRating, ratingCount: nextCount)
              : item,
        )
        .toList();
    _reviews = [
      localReview,
      ..._reviews.where(
        (review) =>
            !(review.orderId == order.id && review.vendorId == vendorId),
      ),
    ];
    notifyListeners();

    try {
      final updated = await _api.rateVendor(
        vendorId: vendorId,
        orderId: order.id,
        customerName: customerName,
        rating: rating,
        comment: comment,
      );
      _vendors = _vendors
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      await loadMarketplace();
      _notice = 'Rating untuk ${updated.name} sudah tersimpan.';
    } catch (_) {
      _isUsingRemote = false;
      _notice = 'Rating disimpan lokal. Backend belum merespons.';
    }
    notifyListeners();
  }

  Future<void> addSellerProduct({
    required AppUser? user,
    required String name,
    required String category,
    required int price,
    required String unit,
    required double stockKg,
    required String freshness,
    required String origin,
    required String description,
    required List<String> tags,
  }) async {
    if (user == null || !user.isSeller) {
      throw const MarketplaceException(
        'Hanya pedagang yang bisa menambah buah.',
      );
    }
    if (name.trim().isEmpty || price <= 0 || stockKg < 0) {
      throw const MarketplaceException('Nama, harga, dan stok wajib valid.');
    }

    final vendor = vendorForSeller(user);
    final product = FruitProduct(
      id: _productId(name),
      name: name.trim(),
      category: category.trim().isEmpty ? 'Buah lokal' : category.trim(),
      vendorId: vendor.id,
      vendorName: vendor.name,
      price: price,
      unit: unit.trim().isEmpty ? 'kg' : unit.trim(),
      stockKg: stockKg,
      freshness: freshness.trim().isEmpty ? 'Segar hari ini' : freshness.trim(),
      origin: origin.trim().isEmpty ? 'Indramayu' : origin.trim(),
      description: description.trim().isEmpty
          ? 'Buah segar dari ${vendor.name}.'
          : description.trim(),
      imageUrl: '',
      tags: tags,
      colorValue: 0xFF2F8F46,
    );

    _ensureVendor(vendor);
    _products = [product, ..._products];
    notifyListeners();

    try {
      final created = await _api.createProduct(
        product: product,
        vendor: vendor,
      );
      _products = _products
          .map((item) => item.id == product.id ? created : item)
          .toList();
      _notice = '${created.name} sudah masuk ke backend.';
    } catch (_) {
      _isUsingRemote = false;
      _notice = '${product.name} ditambahkan lokal. Backend belum merespons.';
    }
    notifyListeners();
  }

  Future<void> adjustStock(FruitProduct product, double delta) async {
    final nextStock = (product.stockKg + delta).clamp(0, 999).toDouble();
    _products = _products
        .map(
          (item) =>
              item.id == product.id ? item.copyWith(stockKg: nextStock) : item,
        )
        .toList();
    notifyListeners();

    try {
      final updated = await _api.updateStock(
        productId: product.id,
        stockKg: nextStock,
      );
      _products = _products
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      _notice = 'Stok ${updated.name} tersinkron ke backend.';
    } catch (_) {
      _isUsingRemote = false;
      _notice = 'Stok diperbarui lokal. Backend belum merespons.';
    }
    notifyListeners();
  }

  void _ensureVendor(Vendor vendor) {
    final exists = _vendors.any((item) => item.id == vendor.id);
    if (!exists) {
      _vendors = [vendor, ..._vendors];
    }
  }

  @override
  void dispose() {
    _stopAutoSync();
    _fcm.dispose();
    _realtime.disconnect();
    super.dispose();
  }
}

String _vendorIdForUser(AppUser user) {
  final identity = '${user.name} ${user.email}'.toLowerCase();
  if (identity.contains('joko')) return 'vendor-joko';
  if (identity.contains('lina')) return 'vendor-lina';
  if (identity.contains('sari')) return 'vendor-sari';
  return 'vendor-${_slug(user.email.split('@').first.isEmpty ? user.name : user.email.split('@').first)}';
}

String _keyword(String value) {
  final parts = value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .split(' ')
      .where((part) => part.length >= 4);
  return parts.isEmpty ? value.toLowerCase() : parts.first;
}

String _slug(String value) {
  final slug = value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'baru' : slug;
}

String _productId(String name) {
  final slug = _slug(name);
  final suffix = DateTime.now().millisecondsSinceEpoch.toString();
  return '$slug-$suffix';
}

String _normalizeIdentity(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

String _normalizePhone(String value) {
  return value.replaceAll(RegExp(r'[^0-9+]'), '');
}

class MarketplaceException implements Exception {
  const MarketplaceException(this.message);

  final String message;

  @override
  String toString() => message;
}
