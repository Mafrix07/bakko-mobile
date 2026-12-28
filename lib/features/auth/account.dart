class Account {
  const Account({required this.phone, this.firstName, this.neighborhood, this.merchantId});

  final String phone;
  final String? firstName;
  final String? neighborhood;

  /// Boutique gérée, selon le serveur. N'ouvre aucun droit : sert à l'affichage.
  final String? merchantId;

  bool get hasProfile => firstName != null;

  /// Réponse de GET /me (aussi la forme gardée dans le stockage sécurisé).
  factory Account.fromJson(Map<String, dynamic> j) {
    final profile = j['profile'] as Map<String, dynamic>?;
    return Account(
      phone: j['phone'] as String,
      firstName: profile?['first_name'] as String?,
      neighborhood: profile?['neighborhood'] as String?,
      merchantId: j['merchant_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'profile': hasProfile ? {'first_name': firstName, 'neighborhood': neighborhood} : null,
        'merchant_id': merchantId,
      };
}
