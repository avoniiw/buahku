class Vendor {
  const Vendor({
    required this.id,
    required this.name,
    required this.market,
    required this.rating,
    required this.ratingCount,
    required this.distanceKm,
    required this.deliveryEta,
    required this.story,
    required this.phone,
  });

  final String id;
  final String name;
  final String market;
  final double rating;
  final int ratingCount;
  final double distanceKm;
  final String deliveryEta;
  final String story;
  final String phone;

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      market: json['market'] as String? ?? '',
      rating: _asDouble(json['rating']),
      ratingCount: _asInt(json['ratingCount'] ?? json['rating_count']),
      distanceKm: _asDouble(json['distanceKm'] ?? json['distance_km']),
      deliveryEta:
          json['deliveryEta'] as String? ??
          json['delivery_eta'] as String? ??
          '30-45 menit',
      story: json['story'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'market': market,
      'rating': rating,
      'ratingCount': ratingCount,
      'distanceKm': distanceKm,
      'deliveryEta': deliveryEta,
      'story': story,
      'phone': phone,
    };
  }

  Vendor copyWith({double? rating, int? ratingCount}) {
    return Vendor(
      id: id,
      name: name,
      market: market,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      distanceKm: distanceKm,
      deliveryEta: deliveryEta,
      story: story,
      phone: phone,
    );
  }
}

class VendorReview {
  const VendorReview({
    required this.id,
    required this.vendorId,
    required this.orderId,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final int id;
  final String vendorId;
  final String orderId;
  final String customerName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  factory VendorReview.fromJson(Map<String, dynamic> json) {
    return VendorReview(
      id: _asInt(json['id']),
      vendorId:
          json['vendorId'] as String? ?? json['vendor_id'] as String? ?? '',
      orderId: json['orderId'] as String? ?? json['order_id'] as String? ?? '',
      customerName:
          json['customerName'] as String? ??
          json['customer_name'] as String? ??
          '',
      rating: _asInt(json['rating']),
      comment: json['comment'] as String? ?? '',
      createdAt:
          DateTime.tryParse(
            json['createdAt'] as String? ?? json['created_at'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }
}

class FruitProduct {
  const FruitProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.vendorId,
    required this.vendorName,
    required this.price,
    required this.unit,
    required this.stockKg,
    required this.freshness,
    required this.origin,
    required this.description,
    required this.imageUrl,
    required this.tags,
    required this.colorValue,
  });

  final String id;
  final String name;
  final String category;
  final String vendorId;
  final String vendorName;
  final int price;
  final String unit;
  final double stockKg;
  final String freshness;
  final String origin;
  final String description;
  final String imageUrl;
  final List<String> tags;
  final int colorValue;

  bool get isAvailable => stockKg > 0;
  String get colorHex =>
      '#${colorValue.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

  FruitProduct copyWith({
    double? stockKg,
    int? price,
    String? freshness,
    List<String>? tags,
  }) {
    return FruitProduct(
      id: id,
      name: name,
      category: category,
      vendorId: vendorId,
      vendorName: vendorName,
      price: price ?? this.price,
      unit: unit,
      stockKg: stockKg ?? this.stockKg,
      freshness: freshness ?? this.freshness,
      origin: origin,
      description: description,
      imageUrl: imageUrl,
      tags: tags ?? this.tags,
      colorValue: colorValue,
    );
  }

  factory FruitProduct.fromJson(Map<String, dynamic> json) {
    return FruitProduct(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? 'Lokal',
      vendorId:
          json['vendorId'] as String? ?? json['vendor_id'] as String? ?? '',
      vendorName:
          json['vendorName'] as String? ?? json['vendor_name'] as String? ?? '',
      price: _asInt(json['price']),
      unit: json['unit'] as String? ?? 'kg',
      stockKg: _asDouble(json['stockKg'] ?? json['stock_kg']),
      freshness: json['freshness'] as String? ?? 'Segar hari ini',
      origin: json['origin'] as String? ?? 'Indramayu',
      description: json['description'] as String? ?? '',
      imageUrl:
          json['imageUrl'] as String? ?? json['image_url'] as String? ?? '',
      tags: _asStringList(json['tags']),
      colorValue: _parseColor(json['color'] ?? json['colorValue']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'vendorId': vendorId,
      'vendorName': vendorName,
      'price': price,
      'unit': unit,
      'stockKg': stockKg,
      'freshness': freshness,
      'origin': origin,
      'description': description,
      'imageUrl': imageUrl,
      'tags': tags,
      'color': colorHex,
    };
  }
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.vendorId,
    required this.name,
    required this.vendorName,
    required this.price,
    required this.unit,
    required this.quantity,
  });

  final String productId;
  final String vendorId;
  final String name;
  final String vendorName;
  final int price;
  final String unit;
  final double quantity;

  int get total => (price * quantity).round();

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId:
          json['productId'] as String? ?? json['product_id'] as String? ?? '',
      vendorId:
          json['vendorId'] as String? ?? json['vendor_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      vendorName:
          json['vendorName'] as String? ?? json['vendor_name'] as String? ?? '',
      price: _asInt(json['price']),
      unit: json['unit'] as String? ?? 'kg',
      quantity: _asDouble(json['quantity']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'vendorId': vendorId,
      'name': name,
      'vendorName': vendorName,
      'price': price,
      'unit': unit,
      'quantity': quantity,
    };
  }
}

class BuahOrder {
  const BuahOrder({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.note,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.serviceFee,
    required this.deliveryFee,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String note;
  final String paymentMethod;
  final List<OrderItem> items;
  final int subtotal;
  final int serviceFee;
  final int deliveryFee;
  final String status;
  final DateTime createdAt;

  int get total => subtotal + serviceFee + deliveryFee;

  Set<String> get vendorNames {
    return items
        .map((item) => item.vendorName)
        .where((name) => name.trim().isNotEmpty)
        .toSet();
  }

  bool get canBeConfirmed => status == 'Menunggu konfirmasi';

  BuahOrder copyWith({String? status}) {
    return BuahOrder(
      id: id,
      customerName: customerName,
      phone: phone,
      address: address,
      note: note,
      paymentMethod: paymentMethod,
      items: items,
      subtotal: subtotal,
      serviceFee: serviceFee,
      deliveryFee: deliveryFee,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory BuahOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return BuahOrder(
      id: json['id'] as String? ?? '',
      customerName:
          json['customerName'] as String? ??
          json['customer_name'] as String? ??
          '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      note: json['note'] as String? ?? '',
      paymentMethod:
          json['paymentMethod'] as String? ??
          json['payment_method'] as String? ??
          'COD',
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => OrderItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
      subtotal: _asInt(json['subtotal']),
      serviceFee: _asInt(json['serviceFee'] ?? json['service_fee']),
      deliveryFee: _asInt(json['deliveryFee'] ?? json['delivery_fee']),
      status: json['status'] as String? ?? 'Menunggu konfirmasi',
      createdAt:
          DateTime.tryParse(
            json['createdAt'] as String? ?? json['created_at'] as String? ?? '',
          ) ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'note': note,
      'paymentMethod': paymentMethod,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'serviceFee': serviceFee,
      'deliveryFee': deliveryFee,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class MarketplaceSnapshot {
  const MarketplaceSnapshot({
    required this.products,
    required this.vendors,
    required this.orders,
    required this.reviews,
  });

  final List<FruitProduct> products;
  final List<Vendor> vendors;
  final List<BuahOrder> orders;
  final List<VendorReview> reviews;
}

double _asDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 0;
  }
  return 0;
}

int _asInt(Object? value) {
  if (value is num) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

List<String> _asStringList(Object? value) {
  if (value is List) {
    return value.map((item) => item.toString()).toList();
  }
  if (value is String && value.trim().isNotEmpty) {
    return value.split(',').map((item) => item.trim()).toList();
  }
  return const [];
}

int _parseColor(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is String) {
    final normalized = value.replaceAll('#', '').trim();
    if (normalized.length == 6) {
      return int.tryParse('FF$normalized', radix: 16) ?? 0xFF2F8F46;
    }
    if (normalized.length == 8) {
      return int.tryParse(normalized, radix: 16) ?? 0xFF2F8F46;
    }
  }
  return 0xFF2F8F46;
}
