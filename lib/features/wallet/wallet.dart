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

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.amount,
    required this.value,
    required this.status,
    required this.label,
    required this.detail,
    required this.createdAt,
  });

  final String id;
  final int amount;

  /// Effet sur le solde : positif pour un gain, négatif pour un forfait ou un retrait.
  final int value;
  final EntryStatus status;
  final String label;
  final String? detail;
  final DateTime createdAt;

  factory LedgerEntry.fromJson(Map<String, dynamic> j) => LedgerEntry(
        id: j['id'] as String,
        amount: j['amount'] as int,
        value: j['value'] as int,
        status: EntryStatus.parse(j['status']),
        label: j['label'] as String,
        detail: j['detail'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

class Wallet {
  const Wallet({required this.balance, required this.entries});

  /// Calculé par le serveur : jamais recalculé dans l'app.
  final int balance;
  final List<LedgerEntry> entries;

  /// Gains en attente de validation (affichage).
  int get incoming => entries.fold(0, (sum, e) => e.status == EntryStatus.pending && e.value > 0 ? sum + e.value : sum);

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
        balance: j['balance'] as int,
        entries: [for (final e in j['entries'] as List) LedgerEntry.fromJson(e as Map<String, dynamic>)],
      );
}
