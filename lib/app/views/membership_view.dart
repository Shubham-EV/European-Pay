import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/loyalty_controller.dart';
import '../data/models/loyalty_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class MembershipView extends GetView<LoyaltyController> {
  const MembershipView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Membership', style: AppTextStyles.pageTitle),
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          final w = controller.wallet.value;
          final isPremium = w.tier == MembershipTier.premium;
          final cycle = controller.billingCycle.value;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              EupayHeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CURRENT TIER', style: AppTextStyles.eyebrow),
                    const SizedBox(height: 6),
                    Text(
                      '${w.tierLabel} — ${w.cashbackRateLabel} Cashback',
                      style: AppTextStyles.pageTitle.copyWith(
                        color: Colors.white,
                        fontSize: 21,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PillBadge(
                          label: 'Month: ${MoneyFormat.euro(w.thisMonthEuro)}',
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          textColor: Colors.white,
                        ),
                        PillBadge(
                          label: 'Streak: ${w.streakDays} days',
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          textColor: Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDF5),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _CycleTab(
                        label: 'Monthly',
                        active: cycle == BillingCycle.monthly,
                        onTap: () => controller.setBillingCycle(BillingCycle.monthly),
                      ),
                    ),
                    Expanded(
                      child: _CycleTab(
                        label: 'Annual • Save 17%',
                        active: cycle == BillingCycle.annual,
                        onTap: () => controller.setBillingCycle(BillingCycle.annual),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _TierCard(
                title: 'Standard • Free',
                badgeLabel: isPremium ? 'Available' : 'Current Plan',
                badgeBg: AppColors.navySoft,
                badgeFg: AppColors.navyDark,
                borderColor: !isPremium ? AppColors.navyDark : AppColors.border,
                bgColor: AppColors.surface,
                perks: const [
                  '1% base cashback on qualifying QR payments',
                  'Bank payouts unlock after €50.00 spend',
                ],
                buttonLabel: isPremium ? 'Switch to Standard' : null,
                outlined: true,
                isLoading: controller.isUpdatingTier.value && isPremium,
                onAction: () => _switch(MembershipTier.standard),
              ),
              const SizedBox(height: 12),
              _TierCard(
                title: 'Premium • ${controller.premiumPriceLabel}*',
                badgeLabel: isPremium ? 'Current Plan' : 'Recommended',
                badgeBg: AppColors.successSoft,
                badgeFg: AppColors.success,
                borderColor: AppColors.success,
                bgColor: AppColors.successBg,
                perks: const [
                  '3% boosted cashback on every merchant scan',
                  'Zero €50 payout wait with priority SEPA',
                  'Exclusive VIP & birthday bonus campaigns',
                ],
                buttonLabel: isPremium ? null : 'Upgrade to Premium',
                isLoading: controller.isUpdatingTier.value && !isPremium,
                onAction: () => _switch(MembershipTier.premium),
              ),
              const SizedBox(height: 8),
              Text(
                '*Illustrative mock pricing & rates (not disclosed in the live app).',
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _switch(MembershipTier target) async {
    final changed = await controller.switchTier(target);
    if (!changed) return;
    Get.snackbar(
      target == MembershipTier.premium ? 'Upgraded to Premium' : 'Plan Updated',
      target == MembershipTier.premium
          ? 'You now earn 3% cashback with waived €50 payout threshold.'
          : 'Switched back to Standard (Free forever).',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.navyDark,
      colorText: Colors.white,
      margin: const EdgeInsets.all(14),
      borderRadius: 12,
    );
  }
}

class _CycleTab extends StatelessWidget {
  const _CycleTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.navyDark : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.title,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeFg,
    required this.borderColor,
    required this.bgColor,
    required this.perks,
    required this.onAction,
    this.buttonLabel,
    this.outlined = false,
    this.isLoading = false,
  });

  final String title;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeFg;
  final Color borderColor;
  final Color bgColor;
  final List<String> perks;
  final String? buttonLabel;
  final bool outlined;
  final bool isLoading;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.pageTitle.copyWith(fontSize: 16),
                ),
              ),
              PillBadge(
                label: badgeLabel,
                backgroundColor: badgeBg,
                textColor: badgeFg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...perks.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, size: 16, color: badgeFg),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (buttonLabel != null) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              label: buttonLabel!,
              outlined: outlined,
              isLoading: isLoading,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
