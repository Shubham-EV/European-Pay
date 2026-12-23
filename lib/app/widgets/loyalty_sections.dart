import 'package:flutter/material.dart';
import '../data/models/loyalty_models.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class WithdrawalProgressCard extends StatelessWidget {
  const WithdrawalProgressCard({
    super.key,
    required this.wallet,
    required this.onActionTap,
  });

  final LoyaltyWallet wallet;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = wallet.isWithdrawalUnlocked;
    final accent = unlocked ? AppColors.success : AppColors.warning;
    final softBg = unlocked ? AppColors.successSoft : AppColors.warningSoft;
    final badgeText = unlocked
        ? 'Unlocked'
        : 'Locked • ${MoneyFormat.euro(wallet.remainingSpendEuro)} left';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                unlocked ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                size: 17,
                color: accent,
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'Withdrawal Progress',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle,
                ),
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: badgeText,
                backgroundColor: softBg,
                textColor: accent,
              ),
            ],
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: wallet.unlockProgress == 0 ? 0.04 : wallet.unlockProgress,
              minHeight: 8,
              backgroundColor: AppColors.navySoft,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: Text(
                  unlocked
                      ? wallet.tier == MembershipTier.premium
                          ? 'Threshold waived for Premium members'
                          : 'Target reached (${MoneyFormat.euro(wallet.merchantSpendEuro)} spent)'
                      : 'Spent ${MoneyFormat.euro(wallet.merchantSpendEuro)} of ${MoneyFormat.euro(wallet.unlockTargetEuro)} target',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onActionTap,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        unlocked ? 'Withdraw' : 'Unlock',
                        style: AppTextStyles.caption.copyWith(
                          color: unlocked ? AppColors.success : AppColors.navyDark,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: unlocked ? AppColors.success : AppColors.navyDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.showDescription = false,
  });

  final LoyaltyTransaction transaction;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final fg = switch (transaction.category) {
      TransactionCategory.cashback => AppColors.success,
      TransactionCategory.referral => AppColors.purple,
      TransactionCategory.withdrawals => AppColors.navyDark,
      _ => AppColors.success,
    };
    final bg = switch (transaction.category) {
      TransactionCategory.cashback => AppColors.successSoft,
      TransactionCategory.referral => AppColors.purpleSoft,
      TransactionCategory.withdrawals => AppColors.navySoft,
      _ => AppColors.successSoft,
    };
    final icon = switch (transaction.category) {
      TransactionCategory.cashback => Icons.percent_rounded,
      TransactionCategory.referral => Icons.group_add_rounded,
      TransactionCategory.withdrawals => Icons.account_balance_rounded,
      _ => Icons.star_rounded,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 2),
                Text(
                  showDescription
                      ? transaction.description
                      : transaction.expiryLabel != null
                          ? '${transaction.groupLabel} • ${transaction.expiryLabel}'
                          : transaction.groupLabel,
                  maxLines: showDescription ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: !showDescription && transaction.expiryLabel != null
                        ? AppColors.warning
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                MoneyFormat.signedEup(transaction.eupAmount),
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 13,
                  color: isCredit ? AppColors.success : AppColors.navyDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                MoneyFormat.signedEuro(transaction.euroAmount),
                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EupayBottomNav extends StatelessWidget {
  const EupayBottomNav({super.key, required this.onTap});

  final ValueChanged<int> onTap;

  static const List<(String, IconData)> _tabs = [
    ('Home', Icons.home_outlined),
    ('History', Icons.receipt_long_outlined),
    ('Scan', Icons.qr_code_scanner_rounded),
    ('Loyalty', Icons.card_giftcard_rounded),
    ('Offers', Icons.local_offer_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final (label, icon) = _tabs[index];
              final active = index == 3;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: active ? 24 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: active ? AppColors.crimson : Colors.transparent,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Icon(
                          icon,
                          size: 21,
                          color: active ? AppColors.navyDark : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? AppColors.navyDark : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
