import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/loyalty_controller.dart';
import '../data/models/loyalty_models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/loyalty_sections.dart';

class PointsHistoryView extends GetView<LoyaltyController> {
  const PointsHistoryView({super.key});

  static const List<(TransactionCategory, String)> _filters = [
    (TransactionCategory.all, 'All'),
    (TransactionCategory.cashback, 'Cashback'),
    (TransactionCategory.bonuses, 'Bonuses'),
    (TransactionCategory.referral, 'Referral'),
    (TransactionCategory.withdrawals, 'Payouts'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Points History', style: AppTextStyles.pageTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Obx(
                () => PillBadge(
                  label: MoneyFormat.eup(controller.wallet.value.availableEup),
                  backgroundColor: AppColors.navySoft,
                  textColor: AppColors.navyDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Obx(
                () => TextField(
                  controller: controller.searchTextController,
                  onChanged: controller.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search reward or payout...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              controller.searchTextController.clear();
                              controller.setSearchQuery('');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final (cat, label) = _filters[index];
                  return Obx(() {
                    final active = controller.selectedFilter.value == cat;
                    return ChoiceChip(
                      label: Text(label),
                      selected: active,
                      onSelected: (_) => controller.setFilter(cat),
                      selectedColor: AppColors.navyDark,
                      backgroundColor: AppColors.surface,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: active ? AppColors.navyDark : AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      showCheckmark: false,
                    );
                  });
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                final items = controller.filteredTransactions;
                if (items.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      StateMessageCard(
                        icon: Icons.search_off_rounded,
                        iconColor: AppColors.navyDark,
                        iconBackground: AppColors.navySoft,
                        title: 'No matching entries',
                        message: 'Try clearing filters or searching another term.',
                        primaryLabel: 'Reset Filters',
                        onPrimaryTap: controller.resetFilters,
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) => TransactionTile(
                    transaction: items[index],
                    showDescription: true,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
