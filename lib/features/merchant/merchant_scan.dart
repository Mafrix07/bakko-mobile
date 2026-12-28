enum MerchantScanStatus {
  pending,
  validated,
  refused,
  awaitingTickets;

  static MerchantScanStatus parse(Object? raw) => switch (raw) {
        'pending' => pending,
        'validated' => validated,
        'refused' => refused,
        'suspended_no_tickets' => awaitingTickets,
        _ => throw FormatException('statut inconnu : $raw'),
      };
}

class MerchantScan {
  const MerchantScan({
    required this.id,
    required this.customerName,
    required this.amount,
    required this.cashback,
    required this.status,
    required this.newCustomer,
    required this.offline,
    required this.payment,
    required this.scannedAt,
  });

  final String id;
  final String customerName;
  final int amount;
  final int cashback;
  final MerchantScanStatus status;
  final bool newCustomer;
  final bool offline;
  final String? payment;
  final DateTime scannedAt;

  factory MerchantScan.fromJson(Map<String, dynamic> j) => MerchantScan(
        id: j['id'] as String,
        customerName: j['customer_name'] as String,
        amount: j['amount'] as int,
        cashback: j['cashback'] as int,
        status: MerchantScanStatus.parse(j['status']),
        newCustomer: j['new_customer'] as bool,
        offline: j['mode'] == 'OFFLINE',
        payment: j['payment_method'] as String?,
        scannedAt: DateTime.parse(j['scanned_at_device'] as String),
      );
}
