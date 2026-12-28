enum QueuedScanStatus { pending, failed }

/// Achat gardé dans le téléphone jusqu'à ce que le serveur l'ait reçu (ou refusé).
class QueuedScan {
  const QueuedScan({
    required this.clientUuid,
    required this.owner,
    required this.code,
    required this.merchantName,
    required this.amount,
    required this.payment,
    required this.scannedAt,
    this.status = QueuedScanStatus.pending,
    this.errorCode,
  });

  /// Clé d'idempotence : la même pour tous les envois de cet achat.
  final String clientUuid;

  /// Compte qui a scanné : un achat ne part jamais avec la session d'un autre.
  final String owner;
  final String code;
  final String merchantName;
  final int amount;
  final String payment;

  /// Indicatif (UTC) : le serveur reste juge de l'âge du scan.
  final DateTime scannedAt;
  final QueuedScanStatus status;
  final String? errorCode;

  bool get isPending => status == QueuedScanStatus.pending;

  QueuedScan retried() => _with(QueuedScanStatus.pending, null);
  QueuedScan failed(String code) => _with(QueuedScanStatus.failed, code);

  QueuedScan _with(QueuedScanStatus status, String? errorCode) => QueuedScan(
        clientUuid: clientUuid,
        owner: owner,
        code: code,
        merchantName: merchantName,
        amount: amount,
        payment: payment,
        scannedAt: scannedAt,
        status: status,
        errorCode: errorCode,
      );

  Map<String, dynamic> toJson() => {
        'client_uuid': clientUuid,
        'owner': owner,
        'code': code,
        'merchant_name': merchantName,
        'amount': amount,
        'payment': payment,
        'scanned_at': scannedAt.toUtc().toIso8601String(),
        'status': status.name,
        'error_code': errorCode,
      };

  factory QueuedScan.fromJson(Map<String, dynamic> j) => QueuedScan(
        clientUuid: j['client_uuid'] as String,
        owner: j['owner'] as String,
        code: j['code'] as String,
        merchantName: j['merchant_name'] as String,
        amount: j['amount'] as int,
        payment: j['payment'] as String,
        scannedAt: DateTime.parse(j['scanned_at'] as String),
        status: QueuedScanStatus.values.byName(j['status'] as String),
        errorCode: j['error_code'] as String?,
      );
}
