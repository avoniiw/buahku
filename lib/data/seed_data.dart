import '../models/marketplace_models.dart';

final seedVendors = <Vendor>[
  const Vendor(
    id: 'vendor-joko',
    name: 'Pak Joko Buah Pasar Indramayu',
    market: 'Pasar Indramayu',
    rating: 0,
    ratingCount: 0,
    distanceKm: 2.4,
    deliveryEta: '25-35 menit',
    story:
        'Lapak buah tradisional dengan stok harian untuk pelanggan sekitar Indramayu.',
    phone: '0812-2407-0960',
  ),
  const Vendor(
    id: 'vendor-lina',
    name: 'Buah Segar Ibu Lina',
    market: 'Karangampel',
    rating: 0,
    ratingCount: 0,
    distanceKm: 4.1,
    deliveryEta: '35-45 menit',
    story:
        'Toko buah kecil menengah yang fokus pada paket buah keluarga dan usaha kuliner.',
    phone: '0821-5500-1122',
  ),
  const Vendor(
    id: 'vendor-sari',
    name: 'Toko Sari Buah Patrol',
    market: 'Patrol',
    rating: 0,
    ratingCount: 0,
    distanceKm: 7.8,
    deliveryEta: '45-60 menit',
    story:
        'Pedagang lokal dengan pilihan buah musiman dan harga pasar yang mudah dipantau.',
    phone: '0857-3300-8899',
  ),
];

final seedProducts = <FruitProduct>[
  const FruitProduct(
    id: 'mangga-gedong',
    name: 'Mangga Gedong Gincu',
    category: 'Buah lokal',
    vendorId: 'vendor-joko',
    vendorName: 'Pak Joko Buah Pasar Indramayu',
    price: 18000,
    unit: 'kg',
    stockKg: 22,
    freshness: 'Dipilah pagi ini',
    origin: 'Indramayu',
    description:
        'Mangga harum dengan tingkat matang sedang, cocok untuk konsumsi keluarga.',
    imageUrl:
        'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=600&q=80',
    tags: ['Lokal', 'Stok jelas', 'Favorit keluarga'],
    colorValue: 0xFFF59E0B,
  ),
  const FruitProduct(
    id: 'pisang-raja',
    name: 'Pisang Raja',
    category: 'Buah harian',
    vendorId: 'vendor-joko',
    vendorName: 'Pak Joko Buah Pasar Indramayu',
    price: 14000,
    unit: 'sisir',
    stockKg: 16,
    freshness: 'Matang bertahap',
    origin: 'Jatibarang',
    description:
        'Pisang manis untuk bekal anak, olahan kue, atau camilan sehat di rumah.',
    imageUrl:
        'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=600&q=80',
    tags: ['Cepat saji', 'Anak-anak', 'Hemat'],
    colorValue: 0xFFEAB308,
  ),
  const FruitProduct(
    id: 'jambu-kristal',
    name: 'Jambu Kristal',
    category: 'Renyah',
    vendorId: 'vendor-lina',
    vendorName: 'Buah Segar Ibu Lina',
    price: 17000,
    unit: 'kg',
    stockKg: 12,
    freshness: 'Baru datang',
    origin: 'Karangampel',
    description:
        'Jambu renyah dengan biji sedikit, pas untuk stok buah segar di kulkas.',
    imageUrl:
        'https://images.unsplash.com/photo-1536511132770-e5058c7e8c46?auto=format&fit=crop&w=600&q=80',
    tags: ['Renyah', 'Vitamin C', 'Stok terbatas'],
    colorValue: 0xFF22C55E,
  ),
  const FruitProduct(
    id: 'jeruk-medan',
    name: 'Jeruk Manis',
    category: 'Vitamin C',
    vendorId: 'vendor-lina',
    vendorName: 'Buah Segar Ibu Lina',
    price: 21000,
    unit: 'kg',
    stockKg: 18,
    freshness: 'Manis segar',
    origin: 'Pasokan pasar Indramayu',
    description:
        'Jeruk manis ukuran sedang untuk konsumsi harian dan paket usaha kuliner.',
    imageUrl:
        'https://images.unsplash.com/photo-1580052614034-c55d20bfee3b?auto=format&fit=crop&w=600&q=80',
    tags: ['Manis', 'Keluarga', 'Usaha kuliner'],
    colorValue: 0xFFF97316,
  ),
  const FruitProduct(
    id: 'semangka-merah',
    name: 'Semangka Merah',
    category: 'Buah potong',
    vendorId: 'vendor-sari',
    vendorName: 'Toko Sari Buah Patrol',
    price: 9000,
    unit: 'kg',
    stockKg: 30,
    freshness: 'Dipotong saat dipesan',
    origin: 'Patrol',
    description:
        'Semangka merah berair untuk acara keluarga, restoran, dan pedagang minuman.',
    imageUrl:
        'https://images.unsplash.com/photo-1563114773-84221bd62daa?auto=format&fit=crop&w=600&q=80',
    tags: ['Segar', 'Harga pasar', 'Bisa potong'],
    colorValue: 0xFFEF4444,
  ),
  const FruitProduct(
    id: 'pepaya-california',
    name: 'Pepaya California',
    category: 'Buah harian',
    vendorId: 'vendor-sari',
    vendorName: 'Toko Sari Buah Patrol',
    price: 12000,
    unit: 'kg',
    stockKg: 9,
    freshness: 'Siap makan',
    origin: 'Indramayu',
    description:
        'Pepaya matang pilihan untuk kebutuhan sarapan sehat dan konsumsi rumah tangga.',
    imageUrl:
        'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&fit=crop&w=600&q=80',
    tags: ['Siap makan', 'Sehat', 'Rumah tangga'],
    colorValue: 0xFFF43F5E,
  ),
];

final seedOrders = <BuahOrder>[
  BuahOrder(
    id: 'BK-2407096',
    customerName: 'Ibu Sari',
    phone: '0813-2000-3500',
    address: 'Jl. Veteran, Indramayu',
    note: 'Pilihkan yang matang sedang.',
    paymentMethod: 'COD',
    items: const [
      OrderItem(
        productId: 'mangga-gedong',
        vendorId: 'vendor-joko',
        name: 'Mangga Gedong Gincu',
        vendorName: 'Pak Joko Buah Pasar Indramayu',
        price: 18000,
        unit: 'kg',
        quantity: 2,
      ),
      OrderItem(
        productId: 'pisang-raja',
        vendorId: 'vendor-joko',
        name: 'Pisang Raja',
        vendorName: 'Pak Joko Buah Pasar Indramayu',
        price: 14000,
        unit: 'sisir',
        quantity: 1,
      ),
    ],
    subtotal: 50000,
    serviceFee: 1500,
    deliveryFee: 7000,
    status: 'Dikonfirmasi pedagang',
    createdAt: DateTime(2026, 6, 5, 8, 45),
  ),
];
