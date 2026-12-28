/// Contenu d'un chevalet : `bakko://scan?m=<boutique>&c=<code>&s=<signature>`.
///
/// Tout le reste (URL web, paramètre en plus, en double, dans un autre ordre, encodé…) est
/// refusé avant le moindre traitement. La signature n'est contrôlée ici que sur sa forme :
/// la vérifier demanderait une clé, et une clé dans l'app serait publique.
class QrPayload {
  const QrPayload._(this.merchantId, this.code, this.signature);

  final String merchantId;
  final String code;
  final String signature;

  static const _maxLength = 220;
  static final _format = RegExp(r'^bakko://scan\?m=([a-z0-9][a-z0-9_-]{0,39})&c=([0-9]{4})&s=([A-Za-z0-9_-]{16,128})$');

  static QrPayload? tryParse(String? raw) {
    if (raw == null || raw.length > _maxLength) return null;
    final m = _format.firstMatch(raw);
    return m == null ? null : QrPayload._(m[1]!, m[2]!, m[3]!);
  }
}
