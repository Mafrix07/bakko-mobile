import 'dart:math';

import 'package:flutter/painting.dart';

/// Mêmes valeurs que bakko-api et la PWA (src/data/catalog.ts).
const redeemMin = 200;
const withdrawMin = 10000;
const withdrawMax = 500000;
const founderBonus = 500;

Color _hex(Object? raw, Color fallback) {
  final m = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(raw is String ? raw : '');
  return m == null ? fallback : Color(0xFF000000 | int.parse(m[1]!, radix: 16));
}

/// Photo envoyée par l'API, ou celle livrée avec l'app.
String? _photo(Object? url, String? bundled) {
  if (url is String && url.startsWith(RegExp('https?://'))) return url;
  if (url is String && url.startsWith('/img/')) return 'assets$url';
  return bundled;
}

const _bundledShops = {
  'ablavi', 'akossiwa', 'freshcut', 'jusco', 'lomesneakers', 'mamaafi', 'pizzadelice', 'pressing', 'techphone', 'tonton', //
};
const _bundledProducts = {
  'ablavi-akoume', 'ablavi-ayimolou', 'ablavi-braise', 'ablavi-fufu', 'ablavi-poisson', 'akossiwa-brushing', 'akossiwa-ongles',
  'akossiwa-soin', 'akossiwa-tresses', 'freshcut-barbe', 'freshcut-coupe-barbe', 'freshcut-degrade', 'freshcut-teinture',
  'jusco-ananas', 'jusco-bissap', 'jusco-cafe', 'jusco-gingembre', 'jusco-mangue', 'lomesneakers-blanches',
  'lomesneakers-casquette', 'lomesneakers-claquettes', 'lomesneakers-running', 'lomesneakers-tshirt', 'mamaafi-huile',
  'mamaafi-lait', 'mamaafi-pates', 'mamaafi-riz', 'mamaafi-savon', 'mamaafi-sucre', 'pizzadelice-ailes', 'pizzadelice-fromages',
  'pizzadelice-poulet', 'pizzadelice-reine', 'pizzadelice-soda', 'pressing-chemise', 'pressing-costume', 'pressing-draps',
  'pressing-pantalon', 'techphone-chargeur', 'techphone-coque', 'techphone-ecouteurs', 'techphone-powerbank', 'techphone-verre',
  'tonton-bissap', 'tonton-frites', 'tonton-menu', 'tonton-poulet', 'tonton-viande', 'tonton-xl', //
};
const _categoryPhotos = {
  'resto': 'tonton-poulet', 'maquis': 'ablavi-braise', 'boissons': 'jusco-mangue', 'barbier': 'freshcut-degrade',
  'beaute': 'akossiwa-tresses', 'mode': 'lomesneakers-blanches', 'tech': 'techphone-ecouteurs', 'epicerie': 'mamaafi-riz',
  'services': 'pressing-chemise', //
};

class Category {
  const Category({required this.id, required this.label, required this.icon, required this.tint, required this.accent, this.photo});

  static const fallback = Category(id: 'services', label: 'Boutique', icon: 'Store', tint: Color(0xFFEEF2F6), accent: Color(0xFF334155));

  final String id;
  final String label;
  final String icon;
  final Color tint;
  final Color accent;
  final String? photo;

  factory Category.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final bundled = _categoryPhotos[id];
    return Category(
      id: id,
      label: j['label'] as String,
      icon: j['icon'] as String? ?? 'Store',
      tint: _hex(j['tint'], fallback.tint),
      accent: _hex(j['accent'], fallback.accent),
      photo: _photo(j['photo_url'], bundled == null ? null : 'assets/img/p/$bundled.webp'),
    );
  }
}

typedef Delivery = ({int fee, String eta});

class Merchant {
  const Merchant({
    required this.id,
    required this.name,
    required this.code,
    required this.rate,
    required this.quarter,
    this.category = Category.fallback,
    this.baseRate,
    this.boosted = false,
    this.boostLabel,
    this.address = '',
    this.lat = 6.137,
    this.lng = 1.212,
    this.rating = 0,
    this.reviews = 0,
    this.photo,
    this.icon = 'Store',
    this.tagline = '',
    this.hours = '',
    this.closesAt = '',
    this.orderable = false,
    this.delivery,
    this.pickupEta,
    this.phone = '',
    this.isNew = false,
  });

  /// Boutique jamais vue sur ce téléphone (hors ligne) : le serveur vérifiera le code.
  const Merchant.unverified(String code) : this(id: null, name: 'Boutique $code', code: code, rate: null, quarter: null);

  final String? id;
  final String name;
  final String code;

  /// Taux en %, boost compris. null : inconnu.
  final int? rate;
  final String? quarter;
  final Category category;
  final int? baseRate;
  final bool boosted;
  final String? boostLabel;
  final String address;
  final double lat;
  final double lng;
  final double rating;
  final int reviews;
  final String? photo;
  final String icon;
  final String tagline;
  final String hours;
  final String closesAt;
  final bool orderable;
  final Delivery? delivery;
  final String? pickupEta;
  final String phone;
  final bool isNew;

  Color get tint => category.tint;
  Color get accent => category.accent;

  /// Estimation affichée : le serveur calcule le vrai gain.
  int? estimate(int amount) => rate == null ? null : amount * rate! ~/ 100;

  factory Merchant.fromJson(Map<String, dynamic> j, [Map<String, Category> categories = const {}]) {
    final boost = j['boost_rate'] as int?;
    final id = j['id'] as String;
    final fee = j['delivery_fee'] as int?;
    double number(Object? v, double fallback) => switch (v) {
          final num n => n.toDouble(),
          final String s => double.tryParse(s) ?? fallback,
          _ => fallback,
        };
    String text(String key) => (j[key] as String? ?? '').trim();
    final boosted = boost != null && boost > 0;
    return Merchant(
      id: id,
      name: j['name'] as String,
      code: j['code'] as String,
      rate: boosted ? boost : j['rate'] as int,
      baseRate: j['rate'] as int,
      boosted: boosted,
      boostLabel: boosted && text('boost_label').isNotEmpty ? text('boost_label') : null,
      quarter: j['quarter'] as String,
      category: categories[j['category_id']] ?? Category.fallback,
      address: text('address'),
      lat: number(j['lat'], 6.137),
      lng: number(j['lng'], 1.212),
      rating: number(j['rating'], 0),
      reviews: j['reviews'] as int? ?? 0,
      photo: _photo(j['photo_url'], _bundledShops.contains(id) ? 'assets/img/m/$id.webp' : null),
      icon: j['icon'] as String? ?? 'Store',
      tagline: text('tagline'),
      hours: text('hours'),
      closesAt: text('closes_at'),
      orderable: j['orderable'] == true,
      delivery: fee == null ? null : (fee: fee, eta: text('delivery_eta')),
      pickupEta: text('pickup_eta').isEmpty ? null : text('pickup_eta'),
      phone: text('phone'),
      isNew: j['is_new'] == true,
    );
  }
}

class Product {
  const Product({required this.id, required this.merchantId, required this.name, required this.price, required this.icon, this.description, this.popular = false, this.available = true, this.photo});

  final String id;
  final String merchantId;
  final String name;
  final int price;
  final String icon;
  final String? description;
  final bool popular;
  final bool available;
  final String? photo;

  static String? bundledPhoto(String id) => _bundledProducts.contains(id) ? 'assets/img/p/$id.webp' : null;

  factory Product.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final description = (j['description'] as String? ?? '').trim();
    return Product(
      id: id,
      merchantId: j['merchant_id'] as String,
      name: j['name'] as String,
      price: j['price'] as int,
      icon: j['icon'] as String? ?? 'Package',
      description: description.isEmpty ? null : description,
      popular: j['popular'] == true,
      available: j['available'] != false,
      photo: _photo(j['photo_url'], bundledPhoto(id)),
    );
  }
}

class Catalog {
  Catalog({required this.merchants, required this.quarters, this.categories = const [], this.products = const []})
      : _byCode = {for (final m in merchants) m.code: m},
        _byId = {for (final m in merchants) m.id!: m},
        _products = {for (final p in products) p.id: p};

  static final empty = Catalog(merchants: const [], quarters: const {});

  /// Quartiers connus d'avance : l'inscription marche même si le catalogue tarde.
  static const _quarters = <String, (double, double)>{
    'Tokoin': (6.153, 1.222), 'Campus UL': (6.1747, 1.211), 'Hédzranawoé': (6.17, 1.24), 'Agoè': (6.224, 1.201),
    'Adidogomé': (6.172, 1.16), 'Bè': (6.14, 1.248), 'Baguida': (6.159, 1.327), 'Nyékonakpoè': (6.13, 1.205),
    'Avedji': (6.19, 1.183), 'Vakpossito': (6.201, 1.172), 'Autre quartier': (6.137, 1.212), //
  };

  final List<Category> categories;
  final List<Merchant> merchants;
  final List<Product> products;

  /// Centre de chaque quartier.
  final Map<String, (double, double)> quarters;
  final Map<String, Merchant> _byCode;
  final Map<String, Merchant> _byId;
  final Map<String, Product> _products;

  List<String> get neighborhoods => (quarters.isEmpty ? _quarters : quarters).keys.toList(growable: false);

  Merchant? byCode(String code) => _byCode[code];
  Merchant? byId(String? id) => _byId[id];
  Product? product(String id) => _products[id];
  Iterable<Product> productsOf(Merchant m) => products.where((p) => p.merchantId == m.id);

  /// Distance par la route, estimée depuis le centre du quartier (en km).
  double distance(Merchant m, String? quarter) {
    final (lat, lng) = quarters[quarter] ?? _quarters[quarter] ?? _quarters['Autre quartier']!;
    const rad = pi / 180;
    final a = pow(sin((m.lat - lat) * rad / 2), 2) + cos(lat * rad) * cos(m.lat * rad) * pow(sin((m.lng - lng) * rad / 2), 2);
    return max(.2, 6371 * 2 * atan2(sqrt(a), sqrt(1 - a)) * 1.3);
  }

  factory Catalog.fromJson(Map<String, dynamic> j) {
    List<Map<String, dynamic>> rows(String key) => (j[key] as List? ?? const []).cast<Map<String, dynamic>>();
    final categories = [for (final c in rows('categories')) Category.fromJson(c)];
    final byId = {for (final c in categories) c.id: c};
    final merchants = [for (final m in j['merchants'] as List) Merchant.fromJson(m as Map<String, dynamic>, byId)];
    final known = {for (final m in merchants) m.id};
    return Catalog(
      categories: categories,
      merchants: merchants,
      products: [for (final p in rows('products')) if (known.contains(p['merchant_id'])) Product.fromJson(p)],
      quarters: {
        for (final n in j['neighborhoods'] as List)
          (n as Map<String, dynamic>)['name'] as String: (
            (n['lat'] as num?)?.toDouble() ?? 6.137,
            (n['lng'] as num?)?.toDouble() ?? 1.212,
          ),
      },
    );
  }
}

/// « 300 m », « 2,4 km ».
String km(double d) => d < 1 ? '${(d * 10).round() * 100} m' : '${d.toStringAsFixed(1).replaceAll('.', ',')} km';
