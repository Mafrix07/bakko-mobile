class Merchant {
  const Merchant({required this.id, required this.name, required this.code, required this.rate, required this.quarter});

  /// Boutique jamais vue sur ce téléphone (hors ligne) : le serveur vérifiera le code.
  const Merchant.unverified(this.code)
      : id = null,
        name = 'Boutique $code',
        rate = null,
        quarter = null;

  final String? id;
  final String name;
  final String code;

  /// Taux en %, boost compris. null : inconnu.
  final int? rate;
  final String? quarter;

  /// Estimation affichée : le serveur calcule le vrai gain.
  int? estimate(int amount) => rate == null ? null : amount * rate! ~/ 100;

  factory Merchant.fromJson(Map<String, dynamic> j) {
    final boost = j['boost_rate'] as int?;
    return Merchant(
      id: j['id'] as String,
      name: j['name'] as String,
      code: j['code'] as String,
      rate: boost != null && boost > 0 ? boost : j['rate'] as int,
      quarter: j['quarter'] as String,
    );
  }
}

class Catalog {
  Catalog({required this.merchants, required this.neighborhoods}) : _byCode = {for (final m in merchants) m.code: m};

  final List<Merchant> merchants;
  final List<String> neighborhoods;
  final Map<String, Merchant> _byCode;

  Merchant? byCode(String code) => _byCode[code];

  factory Catalog.fromJson(Map<String, dynamic> j) => Catalog(
        merchants: [for (final m in j['merchants'] as List) Merchant.fromJson(m as Map<String, dynamic>)],
        neighborhoods: [for (final n in j['neighborhoods'] as List) (n as Map<String, dynamic>)['name'] as String],
      );
}
