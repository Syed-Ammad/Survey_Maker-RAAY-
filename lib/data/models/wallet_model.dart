/// Server-authoritative wallet state (Section 7.1 & 7.2).
class Wallet {
  const Wallet({
    required this.uid,
    required this.credits,
    required this.creditsPending,
    required this.walletPkr,
  });

  final String uid;
  final int credits;
  final int creditsPending;
  final int walletPkr;

  Wallet copyWith({
    int? credits,
    int? creditsPending,
    int? walletPkr,
  }) {
    return Wallet(
      uid: uid,
      credits: credits ?? this.credits,
      creditsPending: creditsPending ?? this.creditsPending,
      walletPkr: walletPkr ?? this.walletPkr,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'credits': credits,
    'creditsPending': creditsPending,
    'walletPkr': walletPkr,
  };

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
    uid: json['uid'] as String,
    credits: (json['credits'] as num).toInt(),
    creditsPending: (json['creditsPending'] as num).toInt(),
    walletPkr: (json['walletPkr'] as num).toInt(),
  );
}

enum LedgerEntryType { earn, spend, pending, release, bonus, payout }

/// Immutable ledger transaction entry.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.uid,
    required this.type,
    required this.amount,
    required this.refId,
    required this.note,
    required this.createdAt,
    this.isPkr = false,
  });

  final String id;
  final String uid;
  final LedgerEntryType type;
  final int amount;
  final String refId;
  final String note;
  final DateTime createdAt;
  final bool isPkr;

  Map<String, dynamic> toJson() => {
    'id': id,
    'uid': uid,
    'type': type.name,
    'amount': amount,
    'refId': refId,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'isPkr': isPkr,
  };

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
    id: json['id'] as String,
    uid: json['uid'] as String,
    type: LedgerEntryType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => LedgerEntryType.earn,
    ),
    amount: (json['amount'] as num).toInt(),
    refId: json['refId'] as String? ?? '',
    note: json['note'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    isPkr: json['isPkr'] as bool? ?? false,
  );
}
