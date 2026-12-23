import 'models/loyalty_models.dart';

class MockLoyaltyData {
  MockLoyaltyData._();

  static const String demoPin = '123456';
  static const int minWithdrawalEup = 100;

  static const LoyaltyWallet initialWallet = LoyaltyWallet(
    availableEup: 500,
    pendingEup: 0,
    thisMonthEup: 0,
    lifetimeEarnedEup: 500,
    lifetimeRedeemedEup: 0,
    streakDays: 0,
    merchantSpendEuro: 0,
    unlockTargetEuro: 50,
    tier: MembershipTier.standard,
    referralCode: 'ST-YA9U',
    referralLink: 'https://european-pay.eu/ref/ST-YA9U',
    nextExpiryLabel: 'Dec 2027',
    termsAccepted: false,
  );

  static const LoyaltyWallet emptyWallet = LoyaltyWallet(
    availableEup: 0,
    pendingEup: 0,
    thisMonthEup: 0,
    lifetimeEarnedEup: 0,
    lifetimeRedeemedEup: 0,
    streakDays: 0,
    merchantSpendEuro: 0,
    unlockTargetEuro: 50,
    tier: MembershipTier.standard,
    referralCode: 'ST-YA9U',
    referralLink: 'https://european-pay.eu/ref/ST-YA9U',
    nextExpiryLabel: '',
    termsAccepted: false,
  );

  static List<LoyaltyTransaction> initialTransactions() => const [
        LoyaltyTransaction(
          id: 'tx-welcome-001',
          title: 'Welcome Bonus',
          description: 'Reward for completing account setup and verification.',
          eupAmount: 500,
          category: TransactionCategory.bonuses,
          groupLabel: 'Today',
          expiryLabel: 'Exp Dec 2027',
        ),
      ];

  static List<ReferralRecord> initialReferrals() => const [
        ReferralRecord(
          id: 'ref-001',
          friendName: 'Camille Laurent',
          statusLabel: 'Joined 2 days ago',
          completed: false,
          rewardEup: 500,
        ),
      ];

  static const List<BankAccount> bankAccounts = [
    BankAccount(
      bankName: 'BNP Paribas',
      maskedIban: 'FR76 •••• •••• 4821',
      arrivalWindow: '1–3 business days',
    ),
    BankAccount(
      bankName: 'Société Générale',
      maskedIban: 'FR76 •••• •••• 9014',
      arrivalWindow: '1–3 business days',
    ),
  ];

  static const List<String> termsSummary = [
    'Earn 1% cashback on Standard and 3% on Premium for qualifying QR payments.',
    'Welcome and referral bonuses award 500 EUP (€5.00) each.',
    'Bank payouts unlock at €50.00 spend on Standard (waived on Premium).',
    'Conversions settle at 100 EUP = €1.00 within 1–3 business days after PIN check.',
    'Unredeemed EUP points expire 12 months from credit date.',
  ];
}
