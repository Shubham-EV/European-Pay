import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/loyalty_controller.dart';
import '../../data/models/loyalty_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class InviteFriendsSheet extends StatelessWidget {
  const InviteFriendsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const InviteFriendsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoyaltyController>();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
          child: Obx(() {
            final w = controller.wallet.value;
            final referrals = controller.referrals;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SheetHandle(),
                Text(
                  'Invite Friends, Earn €5',
                  style: AppTextStyles.pageTitle.copyWith(fontSize: 20),
                ),
                const SizedBox(height: 6),
                const Text(
                  'When a friend joins and completes their first QR payment, you both earn 500 EUP (€5.00).',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderStrong),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR REFERRAL CODE',
                        style: AppTextStyles.eyebrow.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              w.referralCode,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navyDark,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ),
                          PillBadge(
                            label: 'Copy',
                            icon: Icons.copy_rounded,
                            backgroundColor: AppColors.navyDark,
                            textColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            onTap: () async {
                              await controller.copyText(w.referralCode);
                              Get.snackbar(
                                'Code Copied',
                                '${w.referralCode} copied to clipboard.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.navyDark,
                                colorText: Colors.white,
                                margin: const EdgeInsets.all(14),
                                borderRadius: 12,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(w.referralLink, style: AppTextStyles.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        label: 'Share Invite',
                        icon: Icons.share_rounded,
                        onPressed: () => Get.snackbar(
                          'Share Ready',
                          'Simulated share for ${w.referralLink}',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppColors.navyDark,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(14),
                          borderRadius: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Copy Link',
                        icon: Icons.link_rounded,
                        outlined: true,
                        onPressed: () async {
                          await controller.copyText(w.referralLink);
                          Get.snackbar(
                            'Link Copied',
                            'Referral link copied to clipboard.',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppColors.navyDark,
                            colorText: Colors.white,
                            margin: const EdgeInsets.all(14),
                            borderRadius: 12,
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('Referral Tracker', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        label: 'Invited',
                        value: '${referrals.length}',
                        sublabel: 'Friends',
                        accentColor: AppColors.navyDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiCard(
                        label: 'Pending',
                        value: '${controller.pendingReferralsCount}',
                        sublabel: '1st pay',
                        accentColor: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: KpiCard(
                        label: 'Earned',
                        value: MoneyFormat.eup(controller.earnedFromReferralsEup),
                        sublabel: 'Bonus',
                        accentColor: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...referrals.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.friendName, style: AppTextStyles.cardTitle.copyWith(fontSize: 13)),
                                Text(r.statusLabel, style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          PillBadge(
                            label: r.completed
                                ? '+${MoneyFormat.eup(r.rewardEup)}'
                                : 'Pending',
                            backgroundColor: r.completed
                                ? AppColors.successSoft
                                : AppColors.warningSoft,
                            textColor: r.completed
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Simulate Friend Signup (+500 EUP)',
                  outlined: true,
                  onPressed: () {
                    controller.simulateReferralBonus();
                    Get.snackbar(
                      'Referral Reward Credited',
                      'Added +500 EUP (€5.00) to your wallet.',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: AppColors.success,
                      colorText: Colors.white,
                      margin: const EdgeInsets.all(14),
                      borderRadius: 12,
                    );
                  },
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
