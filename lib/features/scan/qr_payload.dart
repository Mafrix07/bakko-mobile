/// Contenu d'un chevalet Bakko. Deux formes acceptées, et rien d'autre :
///  - signée : `bakko://scan?m=<boutique>&c=<code>&s=<signature>` ;
///  - celle de la PWA : `https://…/s/2048`, `BAKKO:2048` ou `2048`.
///
/// On n'en garde que le code à 4 chiffres : l'adresse n'est jamais ouverte. Un code lu vaut un
/// code tapé à la main, et le vendeur doit de toute façon valider l'achat. La signature n'est
/// contrôlée ici que sur sa forme : la vérifier demanderait une clé, et une clé dans l'app
/// serait publique.
class QrPayload {
  const QrPayload._(this.code, {this.merchantId, this.signature});

  final String code;
  final String? merchantId;
  final String? signature;

  static const _maxLength = 220;
  static final _signed = RegExp(r'^bakko://scan\?m=([a-z0-9][a-z0-9_-]{0,39})&c=([0-9]{4})&s=([A-Za-z0-9_-]{16,128})$');
  static final _printed = RegExp(r'^(?:https?://[A-Za-z0-9.-]+(?::[0-9]{1,5})?/s/|BAKKO:)?([0-9]{4})$');

  static QrPayload? tryParse(String? raw) {
    if (raw == null || raw.length > _maxLength) return null;
    final signed = _signed.firstMatch(raw);
    if (signed != null) return QrPayload._(signed[2]!, merchantId: signed[1], signature: signed[3]);
    final printed = _printed.firstMatch(raw);
    return printed == null ? null : QrPayload._(printed[1]!);
  }
}
