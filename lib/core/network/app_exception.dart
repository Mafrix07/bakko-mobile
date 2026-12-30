/// Erreur unique remontée aux écrans : un code stable (ceux de bakko-api), jamais un détail technique.
class AppException implements Exception {
  const AppException(this.code, {this.status, this.retryAfter, this.maybeSent = false});

  static const network = 'network_error';
  static const notAuthenticated = 'not_authenticated';
  static const notFound = 'not_found';
  static const rateLimited = 'rate_limited';
  static const server = 'server_error';

  final String code;
  final int? status;
  final Duration? retryAfter;

  /// La requête a pu atteindre le serveur sans qu'on ait la réponse.
  final bool maybeSent;

  bool get isNetwork => code == network;

  /// Échec passager : réessayer plus tard a un sens.
  bool get isTransient => isNetwork || code == rateLimited || (status ?? 0) >= 500;

  String get message => _messages[code] ?? _messages[server]!;

  @override
  String toString() => 'AppException($code)';

  static String textOf(Object error) => error is AppException ? error.message : _messages[server]!;

  static const _messages = <String, String>{
    network: 'Pas de connexion internet. Réessaie dans un instant.',
    notAuthenticated: 'Ta session a expiré. Reconnecte-toi.',
    notFound: 'Cette page n\'est pas disponible.',
    rateLimited: 'Trop d\'essais. Patiente un peu avant de recommencer.',
    server: 'Petit souci de notre côté. Réessaie dans un instant.',
    'otp_invalid': 'Code incorrect ou expiré.',
    'sms_unavailable': 'Impossible d\'envoyer le SMS pour le moment. Réessaie plus tard.',
    'no_profile': 'Termine ton inscription pour continuer.',
    'invalid_name': 'Ton prénom doit faire entre 2 et 30 lettres.',
    'invalid_neighborhood': 'Choisis ton quartier dans la liste.',
    'invalid_phone': 'Numéro togolais invalide.',
    'invalid_qr': 'Ce QR n\'est pas un chevalet Bakko.',
    'unknown_merchant': 'Ce code ne correspond à aucune boutique Bakko.',
    'invalid_amount': 'Montant invalide.',
    'too_many_pending': 'Tu as déjà 3 achats en attente. Demande au vendeur de les valider.',
    'own_purchase': 'Tu ne peux pas valider un achat dans ta propre boutique.',
    'scan_too_old': 'Ce scan date de plus de 3 jours : il ne peut plus être envoyé.',
    'invalid_offline_scan': 'Scan hors connexion incomplet. Refais-le.',
    'outbox_full': 'Trop d\'achats attendent le réseau. Reconnecte-toi pour les envoyer.',
    'storage_error': 'Impossible d\'enregistrer sur ce téléphone. Réessaie.',
    'insufficient_balance': 'Ton solde ne suffit pas.',
    'below_minimum': 'Retrait possible à partir de 10 000 F.',
    'invalid_operator': 'Choisis un opérateur.',
    'not_orderable': 'Cette boutique ne prend pas de commandes dans l\'app.',
    'no_delivery': 'Cette boutique ne livre pas. Choisis « À emporter ».',
    'invalid_address': 'Précise ton adresse de livraison.',
    'invalid_location': 'Position invalide. Retire-la et indique un repère à la place.',
    'invalid_payment': 'Choisis un moyen de paiement.',
    'empty_cart': 'Ton panier est vide.',
    'invalid_qty': 'Quantité invalide.',
    'unknown_product': 'Un produit n\'existe plus. Vérifie ton panier.',
    'unavailable_product': 'Un produit vient d\'être épuisé. Vérifie ton panier.',
  };
}
