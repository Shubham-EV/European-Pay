import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/loyalty_controller.dart';
import '../data/mock_loyalty_data.dart';
import '../data/models/loyalty_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/loyalty_sections.dart';
import 'membership_view.dart';
import 'points_history_view.dart';
import 'sheets/invite_friends_sheet.dart';
import 'sheets/withdraw_sheet.dart';

class LoyaltyWalletView extends GetView<LoyaltyController> {
  const LoyaltyWalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const SizedBox(width: 38),
                    const Expanded(child: Center(child: EupayBrandMark())),
                    Tooltip(
                      message: 'Demo states',
                      child: Material(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => _showDemoSheet(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.tune_rounded,
                              size: 19,
                              color: AppColors.navyDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: Obx(() {
          switch (controller.viewState.value) {
            case AppViewState.loading:
              return const LoyaltySkeletonLoader();
            case AppViewState.error:
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                children: [
                  StateMessageCard(
                    icon: Icons.warning_amber_rounded,
                    iconColor: AppColors.crimson,
                    iconBackground: AppColors.crimsonSoft,
                    borderColor: AppColors.crimsonBorder,
                    buttonColor: AppColors.crimson,
                    title: "Couldn't refresh wallet",
                    message: controller.errorMessage.value.isEmpty
                        ? 'A temporary error occurred. Please try again.'
                        : controller.errorMessage.value,
                    primaryLabel: 'Try Again',
                    onPrimaryTap: controller.refreshWallet,
                  ),
                ],
              );
            case AppViewState.empty:
              return _buildEmpty(context);
            case AppViewState.loaded:
              return _buildLoaded(context);
          }
        }),
        bottomNavigationBar: EupayBottomNav(
          onTap: (index) {
            if (index == 3) return;
            if (index == 1) {
              Get.to(() => const PointsHistoryView());
              return;
            }
            Get.snackbar(
              'Loyalty Wallet Focus',
              'This prototype focuses on the Loyalty Wallet flow.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: AppColors.navyDark,
              colorText: Colors.white,
              margin: const EdgeInsets.all(14),
              borderRadius: 12,
              duration: const Duration(seconds: 2),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        EupayHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('LOYALTY WALLET', style: AppTextStyles.eyebrow),
              const SizedBox(height: 8),
              const Text('0 EUP', style: AppTextStyles.displayBalance),
              const SizedBox(height: 4),
              Text(
                '≈ €0.00 • Start earning on your first QR payment',
                style: AppTextStyles.caption.copyWith(color: const Color(0xFFDCE6FB)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        StateMessageCard(
          icon: Icons.card_giftcard_rounded,
          iconColor: AppColors.navyDark,
          iconBackground: AppColors.navySoft,
          title: 'No rewards earned yet',
          message:
              'Pay with EU Pay QR at participating merchants to earn cashback — or invite a friend for €5.',
          primaryLabel: 'Simulate €50 Payment',
          onPrimaryTap: () => controller.simulateMerchantPayment(amountEuro: 50),
          secondaryLabel: 'Invite Friends (+€5)',
          onSecondaryTap: () => InviteFriendsSheet.show(context),
        ),
      ],
    );
  }

  Widget _buildLoaded(BuildContext context) {
    final w = controller.wallet.value;
    final txList = controller.transactions;
    final txLabel =
        txList.length == 1 ? '1 transaction' : '${txList.length} transactions';

    return RefreshIndicator(
      color: AppColors.navyDark,
      onRefresh: controller.refreshWallet,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hPad = constraints.maxWidth < 360 ? 12.0 : 16.0;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 24),
            children: [
              EupayHeroCard(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('LOYALTY WALLET', style: AppTextStyles.eyebrow),
                        ),
                        PillBadge(
                          label: '${w.tierLabel} • ${w.cashbackRateLabel}',
                          backgroundColor: Colors.white.withValues(alpha: 0.17),
                          textColor: Colors.white,
                          onTap: () => Get.to(() => const MembershipView()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              MoneyFormat.eup(w.availableEup).replaceAll(' EUP', ''),
                              style: AppTextStyles.displayBalance,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 5),
                          child: Text(
                            'EUP',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD5E2FA),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      w.isWithdrawalUnlocked
                          ? '≈ ${MoneyFormat.euro(w.availableEuro)} cash value • Ready for bank payout'
                          : '≈ ${MoneyFormat.euro(w.availableEuro)} cash value • Unlock payouts at ${MoneyFormat.euro(w.unlockTargetEuro)} spend',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFDCE6FB),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (w.nextExpiryLabel.isNotEmpty)
                            PillBadge(
                              label: 'Expires ${w.nextExpiryLabel}',
                              backgroundColor: AppColors.crimson.withValues(alpha: 0.30),
                              textColor: const Color(0xFFFFE6E8),
                              icon: Icons.schedule_rounded,
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _HeroBtn(
                                label: 'History',
                                onTap: () => Get.to(() => const PointsHistoryView()),
                              ),
                              const SizedBox(width: 6),
                              _HeroBtn(
                                label: 'Rules',
                                onTap: () => _showRulesSheet(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: KpiCard(
                      label: 'Pending',
                      value: MoneyFormat.eup(w.pendingEup),
                      sublabel: MoneyFormat.euro(w.pendingEuro),
                      accentColor: AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: KpiCard(
                      label: 'This Month',
                      value: MoneyFormat.eup(w.thisMonthEup),
                      sublabel: MoneyFormat.euro(w.thisMonthEuro),
                      accentColor: AppColors.navyDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: KpiCard(
                      label: 'Streak',
                      value: '${w.streakDays} ${w.streakDays == 1 ? 'day' : 'days'}',
                      sublabel: w.streakDays == 0 ? 'Start today' : 'Active',
                      accentColor: AppColors.crimson,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WithdrawalProgressCard(
                wallet: w,
                onActionTap: () => WithdrawSheet.show(context),
              ),
              const SizedBox(height: 16),
              const Text('Quick Actions', style: AppTextStyles.sectionTitle),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickActionCard(
                      title: 'Withdraw',
                      subtitle: w.isWithdrawalUnlocked
                          ? 'Ready for payout'
                          : 'Locked • ${MoneyFormat.euro(w.remainingSpendEuro)} left',
                      icon: Icons.account_balance_wallet_rounded,
                      iconBackground: w.isWithdrawalUnlocked
                          ? AppColors.successSoft
                          : AppColors.warningSoft,
                      iconColor: w.isWithdrawalUnlocked
                          ? AppColors.success
                          : AppColors.warning,
                      onTap: () => WithdrawSheet.show(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickActionCard(
                      title: 'Invite Friends',
                      subtitle: 'Earn €5 each',
                      icon: Icons.group_add_rounded,
                      iconBackground: AppColors.successSoft,
                      iconColor: AppColors.success,
                      onTap: () => InviteFriendsSheet.show(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: QuickActionCard(
                      title: 'Membership',
                      subtitle: '${w.tierLabel} • ${w.cashbackRateLabel}',
                      icon: Icons.workspace_premium_rounded,
                      iconBackground: AppColors.navySoft,
                      iconColor: AppColors.navyDark,
                      onTap: () => Get.to(() => const MembershipView()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: QuickActionCard(
                      title: 'Rules & Terms',
                      subtitle: 'Payout & expiry info',
                      icon: Icons.gavel_rounded,
                      iconBackground: AppColors.purpleSoft,
                      iconColor: AppColors.purple,
                      onTap: () => _showRulesSheet(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Lifetime Earned', style: AppTextStyles.caption),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${MoneyFormat.eup(w.lifetimeEarnedEup)} (${MoneyFormat.euro(w.lifetimeEarnedEuro)})',
                              style: AppTextStyles.cardTitle.copyWith(
                                fontSize: 13,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: AppColors.border,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Lifetime Redeemed', style: AppTextStyles.caption),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${MoneyFormat.eup(w.lifetimeRedeemedEup)} (${MoneyFormat.euro(w.lifetimeRedeemedEuro)})',
                              style: AppTextStyles.cardTitle.copyWith(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Recent Activity ($txLabel)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sectionTitle.copyWith(fontSize: 14),
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.to(() => const PointsHistoryView()),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navyDark,
                              height: 1.0,
                            ),
                          ),
                          SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: AppColors.navyDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...txList.take(3).map(
                    (tx) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TransactionTile(transaction: tx),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  void _showRulesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Text(
                  'Programme Rules & Terms',
                  style: AppTextStyles.pageTitle.copyWith(fontSize: 19),
                ),
                const SizedBox(height: 12),
                ...MockLoyaltyData.termsSummary.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${entry.key + 1}. ${entry.value}',
                          style: AppTextStyles.body,
                        ),
                      ),
                    ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Got it',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDemoSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Text(
                  'Demo State Switcher',
                  style: AppTextStyles.pageTitle.copyWith(fontSize: 19),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Quickly preview loading, empty, error, and unlocked payout states.',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 10),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline, color: AppColors.success),
                  title: const Text('Loaded (500 EUP)'),
                  onTap: () {
                    controller.showLoadedState();
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.hourglass_bottom_rounded, color: AppColors.navyDark),
                  title: const Text('Loading Shimmer'),
                  onTap: () {
                    controller.showLoadingState();
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.inbox_outlined, color: AppColors.warning),
                  title: const Text('Empty Wallet (0 EUP)'),
                  onTap: () {
                    controller.showEmptyState();
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.error_outline, color: AppColors.crimson),
                  title: const Text('Error State (Retry)'),
                  onTap: () {
                    controller.showErrorState();
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_open_rounded, color: AppColors.success),
                  title: const Text('Simulate €50 Spend (Unlock)'),
                  onTap: () {
                    controller.simulateMerchantPayment(amountEuro: 50);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 6),
                PrimaryButton(
                  label: 'Reset Demo Data',
                  outlined: true,
                  onPressed: () {
                    Navigator.of(context).pop();
                    controller.loadInitialData();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBtn extends StatelessWidget {
  const _HeroBtn({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.17),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
