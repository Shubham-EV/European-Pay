enum AppViewState { loading, loaded, empty, error }

enum MembershipTier { standard, premium }

enum BillingCycle { monthly, annual }

enum TransactionCategory { all, cashback, bonuses, referral, withdrawals }

enum WithdrawUnit { eup, euro }

enum WithdrawStep { form, pin, processing, success, error }

class LoyaltyWallet {
  final int availableEup;
  final int pendingEup;
  final int thisMonthEup;
  final int lifetimeEarnedEup;
  final int lifetimeRedeemedEup;
  final int streakDays;
  final double merchantSpendEuro;
  final double unlockTargetEuro;
  final MembershipTier tier;
  final String referralCode;
  final String referralLink;
  final String nextExpiryLabel;
  final bool termsAccepted;

  const LoyaltyWallet({
    required this.availableEup,
    required this.pendingEup,
    required this.thisMonthEup,
    required this.lifetimeEarnedEup,
    required this.lifetimeRedeemedEup,
    required this.streakDays,
    required this.merchantSpendEuro,
    required this.unlockTargetEuro,
    required this.tier,
    required this.referralCode,
    required this.referralLink,
    required this.nextExpiryLabel,
    required this.termsAccepted,
  });

  static const int eupPerEuro = 100;

  double get availableEuro => availableEup / eupPerEuro;
  double get pendingEuro => pendingEup / eupPerEuro;
  double get thisMonthEuro => thisMonthEup / eupPerEuro;
  double get lifetimeEarnedEuro => lifetimeEarnedEup / eupPerEuro;
  double get lifetimeRedeemedEuro => lifetimeRedeemedEup / eupPerEuro;

  bool get isWithdrawalUnlocked =>
      tier == MembershipTier.premium || merchantSpendEuro >= unlockTargetEuro;

  double get remainingSpendEuro {
    final diff = unlockTargetEuro - merchantSpendEuro;
    return diff > 0 ? diff : 0;
  }

  double get unlockProgress {
    if (tier == MembershipTier.premium || unlockTargetEuro <= 0) {
      return 1.0;
    }
    return (merchantSpendEuro / unlockTargetEuro).clamp(0.0, 1.0);
  }

  String get tierLabel => tier == MembershipTier.premium ? 'Premium' : 'Standard';
  String get cashbackRateLabel => tier == MembershipTier.premium ? '3%' : '1%';

  LoyaltyWallet copyWith({
    int? availableEup,
    int? pendingEup,
    int? thisMonthEup,
    int? lifetimeEarnedEup,
    int? lifetimeRedeemedEup,
    int? streakDays,
    double? merchantSpendEuro,
    double? unlockTargetEuro,
    MembershipTier? tier,
    String? nextExpiryLabel,
    bool? termsAccepted,
  }) {
    return LoyaltyWallet(
      availableEup: availableEup ?? this.availableEup,
      pendingEup: pendingEup ?? this.pendingEup,
      thisMonthEup: thisMonthEup ?? this.thisMonthEup,
      lifetimeEarnedEup: lifetimeEarnedEup ?? this.lifetimeEarnedEup,
      lifetimeRedeemedEup: lifetimeRedeemedEup ?? this.lifetimeRedeemedEup,
      streakDays: streakDays ?? this.streakDays,
      merchantSpendEuro: merchantSpendEuro ?? this.merchantSpendEuro,
      unlockTargetEuro: unlockTargetEuro ?? this.unlockTargetEuro,
      tier: tier ?? this.tier,
      referralCode: referralCode,
      referralLink: referralLink,
      nextExpiryLabel: nextExpiryLabel ?? this.nextExpiryLabel,
      termsAccepted: termsAccepted ?? this.termsAccepted,
    );
  }
}

class LoyaltyTransaction {
  final String id;
  final String title;
  final String description;
  final int eupAmount;
  final TransactionCategory category;
  final String groupLabel;
  final String? expiryLabel;

  const LoyaltyTransaction({
    required this.id,
    required this.title,
    required this.description,
    required this.eupAmount,
    required this.category,
    required this.groupLabel,
    this.expiryLabel,
  });

  double get euroAmount => eupAmount / LoyaltyWallet.eupPerEuro;
  bool get isCredit => eupAmount >= 0;
}

class ReferralRecord {
  final String id;
  final String friendName;
  final String statusLabel;
  final bool completed;
  final int rewardEup;

  const ReferralRecord({
    required this.id,
    required this.friendName,
    required this.statusLabel,
    required this.completed,
    required this.rewardEup,
  });
}

class BankAccount {
  final String bankName;
  final String maskedIban;
  final String arrivalWindow;

  const BankAccount({
    required this.bankName,
    required this.maskedIban,
    required this.arrivalWindow,
  });
}

class MoneyFormat {
  MoneyFormat._();

  static String eup(int amount) {
    final abs = amount.abs();
    final str = abs.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return amount < 0 ? '-$str EUP' : '$str EUP';
  }

  static String signedEup(int amount) => '${amount > 0 ? '+' : ''}${eup(amount)}';

  static String euro(double amount) {
    final abs = amount.abs().toStringAsFixed(2);
    return amount < 0 ? '-€$abs' : '€$abs';
  }

  static String signedEuro(double amount) =>
      '${amount > 0 ? '+' : ''}${euro(amount)}';
}
