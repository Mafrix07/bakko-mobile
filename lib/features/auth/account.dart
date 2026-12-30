import '../../core/utils/format.dart';

class Account {
  const Account({required this.phone, this.firstName, this.neighborhood, this.memberNo = 0, this.referralCode = '', this.founder = true, this.invited = 0, this.invitedActive = 0, this.merchantId});

  final String phone;
  final String? firstName;
  final String? neighborhood;
  final int memberNo;
  final String referralCode;
  final bool founder;

  /// Amis inscrits avec le code, et ceux qui ont déjà un achat validé.
  final int invited;
  final int invitedActive;

  /// Boutique gérée, selon le serveur. N'ouvre aucun droit : sert à l'affichage.
  final String? merchantId;

  bool get hasProfile => firstName != null;
  String get initial => (firstName ?? 'B').substring(0, 1).toUpperCase();
  String get prettyNumber => '+228 ${prettyPhone(phone)}';

  /// Réponse de GET /me (aussi la forme gardée dans le stockage sécurisé).
  factory Account.fromJson(Map<String, dynamic> j) {
    final profile = j['profile'] as Map<String, dynamic>?;
    final referrals = j['referrals'] as Map<String, dynamic>?;
    return Account(
      phone: j['phone'] as String,
      firstName: profile?['first_name'] as String?,
      neighborhood: profile?['neighborhood'] as String?,
      memberNo: profile?['member_no'] as int? ?? 0,
      referralCode: profile?['referral_code'] as String? ?? '',
      founder: profile?['founder'] != false,
      invited: referrals?['invited'] as int? ?? 0,
      invitedActive: referrals?['active'] as int? ?? 0,
      merchantId: j['merchant_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'profile': hasProfile
            ? {
                'first_name': firstName,
                'neighborhood': neighborhood,
                'member_no': memberNo,
                'referral_code': referralCode,
                'founder': founder,
              }
            : null,
        'referrals': {'invited': invited, 'active': invitedActive},
        'merchant_id': merchantId,
      };
}
