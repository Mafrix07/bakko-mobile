enum EntryStatus {
  pending,
  validated,
  refused;

  static EntryStatus parse(Object? raw) => switch (raw) {
        'validated' => validated,
        'refused' => refused,
        _ => pending,
      };
}

enum EntryKind {
  purchase,
  order,
  bonus,
  redeem,
  withdraw;

  static EntryKind parse(Object? raw) => values.asNameMap()[raw] ?? purchase;
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.amount,
    required this.value,
    required this.status,
    required this.label,
    required this.detail,
    required this.createdAt,
    this.kind = EntryKind.purchase,
    this.updatedAt,
    this.merchantId,
    this.orderId,
    this.celebrated = true,
  });

  final String id;
  final EntryKind kind;
  final int amount;

  /// Effet sur le solde : positif pour un gain, négatif pour un forfait ou un retrait.
  final int value;
  final EntryStatus status;
  final String label;
  final String? detail;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? merchantId;
  final String? orderId;

  /// La fête (pièces, son) a déjà été montrée.
  final bool celebrated;

  bool get isPurchase => kind == EntryKind.purchase || kind == EntryKind.order;

  factory LedgerEntry.fromJson(Map<String, dynamic> j) => LedgerEntry(
        id: j['id'] as String,
        kind: EntryKind.parse(j['kind']),
        amount: j['amount'] as int,
        value: j['value'] as int,
        status: EntryStatus.parse(j['status']),
        label: j['label'] as String,
        detail: j['detail'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
        updatedAt: DateTime.tryParse(j['updated_at'] as String? ?? ''),
        merchantId: j['merchant_id'] as String?,
        orderId: j['order_id'] as String?,
        celebrated: j['celebrated'] != false,
      );
}

class Wallet {
  Wallet({required this.balance, required this.entries, this.nextCursor});

  /// Calculé par le serveur : jamais recalculé dans l'app.
  final int balance;
  final List<LedgerEntry> entries;
  final String? nextCursor;

  /// Gains en attente de validation (hors bonus, montré à part).
  late final int pending = _sum((e) => e.status == EntryStatus.pending && e.value > 0 && e.kind != EntryKind.bonus);

  late final LedgerEntry? lockedBonus =
      entries.where((e) => e.kind == EntryKind.bonus && e.status == EntryStatus.pending).firstOrNull;

  late final int earnedTotal = _sum((e) => e.status == EntryStatus.validated && e.value > 0);

  late final int purchases = entries.where((e) => e.isPurchase && e.status == EntryStatus.validated).length;

  int earnedMonth(DateTime now) {
    final start = DateTime(now.year, now.month);
    return _sum((e) => e.status == EntryStatus.validated && e.value > 0 && !e.createdAt.toLocal().isBefore(start));
  }

  int _sum(bool Function(LedgerEntry) test) => entries.where(test).fold(0, (sum, e) => sum + e.value);

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
        balance: j['balance'] as int,
        entries: [for (final e in j['entries'] as List) LedgerEntry.fromJson(e as Map<String, dynamic>)],
        nextCursor: j['next_cursor'] as String?,
      );
}
