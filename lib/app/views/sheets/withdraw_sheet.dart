import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/loyalty_controller.dart';
import '../../controllers/withdraw_controller.dart';
import '../../data/models/loyalty_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class WithdrawSheet extends StatelessWidget {
  const WithdrawSheet({super.key});

  static Future<void> show(BuildContext context) {
    Get.find<WithdrawController>().resetFlow();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const WithdrawSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loyalty = Get.find<LoyaltyController>();
    final controller = Get.find<WithdrawController>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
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
              final w = loyalty.wallet.value;
              if (!w.isWithdrawalUnlocked) {
                return _buildLocked(context, w, loyalty);
              }
              return switch (controller.step.value) {
                WithdrawStep.form => _buildForm(w, controller),
                WithdrawStep.pin => _buildPin(controller),
                WithdrawStep.processing => _buildProcessing(controller),
                WithdrawStep.success => _buildResult(
                    icon: Icons.check_circle_rounded,
                    iconColor: AppColors.success,
                    iconBackground: AppColors.successSoft,
                    title: 'Withdrawal Submitted!',
                    highlightText:
                        '-${MoneyFormat.eup(controller.pendingAmountEup.value)}  •  ${MoneyFormat.euro(controller.pendingAmountEup.value / LoyaltyWallet.eupPerEuro)}',
                    highlightColor: AppColors.success,
                    message:
                        'Sending to ${controller.selectedBank.bankName} (${controller.selectedBank.maskedIban}).\nExpected arrival: ${controller.selectedBank.arrivalWindow}.',
                    primaryLabel: 'Back to Wallet',
                    onPrimaryTap: () => Navigator.of(context).pop(),
                  ),
                WithdrawStep.error => _buildResult(
                    icon: Icons.error_outline_rounded,
                    iconColor: AppColors.crimson,
                    iconBackground: AppColors.crimsonSoft,
                    buttonColor: AppColors.crimson,
                    title: "Payout Couldn't Complete",
                    message:
                        'The simulated banking gateway failed. No points were deducted.',
                    primaryLabel: 'Retry Payout',
                    onPrimaryTap: controller.retryFromError,
                    secondaryLabel: 'Edit Amount',
                    onSecondaryTap: controller.backToForm,
                  ),
              };
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildLocked(
    BuildContext context,
    LoyaltyWallet w,
    LoyaltyController loyalty,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Text('Withdrawal Locked', style: AppTextStyles.pageTitle.copyWith(fontSize: 19)),
        const SizedBox(height: 6),
        Text(
          'Reach ${MoneyFormat.euro(w.unlockTargetEuro)} in qualifying EU Pay merchant spend to unlock SEPA bank withdrawals.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: w.unlockProgress == 0 ? 0.04 : w.unlockProgress,
            minHeight: 9,
            backgroundColor: AppColors.navySoft,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.warning),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            PillBadge(
              label: 'Spent ${MoneyFormat.euro(w.merchantSpendEuro)}',
              backgroundColor: AppColors.navySoft,
              textColor: AppColors.navyDark,
            ),
            PillBadge(
              label: '${MoneyFormat.euro(w.remainingSpendEuro)} remaining',
              backgroundColor: AppColors.warningSoft,
              textColor: AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Text(
            '1. Spend €50 at participating EU Pay merchants\n2. Enter amount & verify 6-digit PIN\n3. Receive SEPA transfer in 1–3 business days',
            style: AppTextStyles.body,
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'Simulate €50 Spend (Demo)',
          onPressed: () => loyalty.simulateMerchantPayment(amountEuro: 50),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Close',
          outlined: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildForm(LoyaltyWallet w, WithdrawController controller) {
    final unit = controller.unit.value;
    final previewEuro = controller.pendingAmountEup.value / LoyaltyWallet.eupPerEuro;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHandle(),
        Row(
          children: [
            Expanded(
              child: Text(
                'Withdraw to Bank',
                style: AppTextStyles.pageTitle.copyWith(fontSize: 19),
              ),
            ),
            PillBadge(
              label: MoneyFormat.eup(w.availableEup),
              backgroundColor: AppColors.navySoft,
              textColor: AppColors.navyDark,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Amount', style: AppTextStyles.cardTitle),
            Row(
              children: [
                _UnitChip(
                  label: 'EUP',
                  active: unit == WithdrawUnit.eup,
                  onTap: () => controller.switchUnit(WithdrawUnit.eup),
                ),
                const SizedBox(width: 6),
                _UnitChip(
                  label: '€',
                  active: unit == WithdrawUnit.euro,
                  onTap: () => controller.switchUnit(WithdrawUnit.euro),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.amountController,
          onChanged: controller.onAmountChanged,
          keyboardType: TextInputType.numberWithOptions(decimal: unit == WithdrawUnit.euro),
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            suffixText: unit == WithdrawUnit.eup ? 'EUP' : 'EUR',
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.applyPreset(0.25),
                child: const Text('25%'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.applyPreset(0.5),
                child: const Text('50%'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: () => controller.applyPreset(1.0),
                child: const Text('Max'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'You will receive ${MoneyFormat.euro(previewEuro)} • Min 100 EUP (€1.00)',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        const Text('Bank Account', style: AppTextStyles.cardTitle),
        const SizedBox(height: 8),
        ...List.generate(controller.bankAccounts.length, (i) {
          final bank = controller.bankAccounts[i];
          final selected = controller.selectedBankIndex.value == i;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () => controller.selectedBankIndex.value = i,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected ? AppColors.navyTint : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppColors.navyDark : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_rounded, color: AppColors.navyDark),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(bank.bankName, style: AppTextStyles.cardTitle.copyWith(fontSize: 13)),
                          Text(bank.maskedIban, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: selected ? AppColors.navyDark : AppColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        InkWell(
          onTap: () {
            controller.termsChecked.value = !controller.termsChecked.value;
            controller.formError.value = '';
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: controller.termsChecked.value,
                    onChanged: (v) {
                      controller.termsChecked.value = v ?? false;
                      controller.formError.value = '';
                    },
                    activeColor: AppColors.navyDark,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'I accept the Programme Terms.',
                    style: AppTextStyles.caption,
                  ),
                ),
              ],
            ),
          ),
        ),
        SwitchListTile(
          value: controller.simulatePayoutError.value,
          onChanged: (v) => controller.simulatePayoutError.value = v,
          contentPadding: EdgeInsets.zero,
          activeThumbColor: AppColors.crimson,
          title: const Text('Simulate payout error (demo)', style: AppTextStyles.caption),
        ),
        if (controller.formError.value.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.crimsonSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.crimsonBorder),
            ),
            child: Text(
              controller.formError.value,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.crimsonDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        PrimaryButton(
          label: 'Continue to 6-Digit PIN',
          onPressed: controller.continueToPin,
        ),
      ],
    );
  }

  Widget _buildResult({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String message,
    required String primaryLabel,
    required VoidCallback onPrimaryTap,
    String? highlightText,
    Color? highlightColor,
    String? secondaryLabel,
    VoidCallback? onSecondaryTap,
    Color? buttonColor,
  }) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: 6),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.pageTitle.copyWith(fontSize: 19),
          ),
          if (highlightText != null) ...[
            const SizedBox(height: 6),
            Text(
              highlightText,
              textAlign: TextAlign.center,
              style: AppTextStyles.pageTitle.copyWith(
                fontSize: 19,
                color: highlightColor ?? AppColors.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: primaryLabel,
            backgroundColor: buttonColor,
            onPressed: onPrimaryTap,
          ),
          if (secondaryLabel != null && onSecondaryTap != null) ...[
            const SizedBox(height: 10),
            PrimaryButton(
              label: secondaryLabel,
              outlined: true,
              onPressed: onSecondaryTap,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProcessing(WithdrawController controller) {
    final eup = controller.pendingAmountEup.value;
    final euro = eup / LoyaltyWallet.eupPerEuro;

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.navySoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                strokeWidth: 3.4,
                color: AppColors.navyDark,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Submitting SEPA Payout',
            textAlign: TextAlign.center,
            style: AppTextStyles.pageTitle.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 6),
          Text(
            'Sending ${MoneyFormat.euro(euro)} (${MoneyFormat.eup(eup)}) to ${controller.selectedBank.bankName}.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 16),
          PillBadge(
            label: '1–3 business days • Secured transfer',
            icon: Icons.verified_user_outlined,
            backgroundColor: AppColors.navySoft,
            textColor: AppColors.navyDark,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  Widget _buildPin(WithdrawController controller) {
    final eup = controller.pendingAmountEup.value;
    final hasError = controller.pinError.value.isNotEmpty;

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          Text('Authorize Withdrawal', style: AppTextStyles.pageTitle.copyWith(fontSize: 19)),
          const SizedBox(height: 6),
          Text(
            '${MoneyFormat.eup(eup)} (${MoneyFormat.euro(eup / LoyaltyWallet.eupPerEuro)}) to ${controller.selectedBank.bankName}',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 18),
          _PinDigitBoxes(
            controller: controller.pinController,
            hasError: hasError,
            onChanged: () {
              if (controller.pinError.value.isNotEmpty) {
                controller.pinError.value = '';
              }
            },
          ),
          const SizedBox(height: 8),
          Text(
            'Demo PIN: 123456',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
          if (hasError) ...[
            const SizedBox(height: 8),
            Text(
              controller.pinError.value,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.crimson,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 18),
          PrimaryButton(label: 'Confirm Payout', onPressed: controller.confirmPin),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Back', outlined: true, onPressed: controller.backToForm),
        ],
      ),
    );
  }
}

class _PinDigitBoxes extends StatelessWidget {
  const _PinDigitBoxes({
    required this.controller,
    required this.hasError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool hasError;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final text = value.text;
              return Row(
                children: List.generate(6, (index) {
                  final digit = index < text.length ? text[index] : '';
                  final isCurrent = index == text.length && text.length < 6;
                  final borderColor = hasError
                      ? AppColors.crimson
                      : isCurrent || digit.isNotEmpty
                          ? AppColors.navyDark
                          : AppColors.borderStrong;
                  return Expanded(
                    child: Container(
                      height: 54,
                      margin: EdgeInsets.only(right: index == 5 ? 0 : 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: borderColor,
                          width: isCurrent || hasError ? 1.6 : 1.1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        digit,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navyDark,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          Positioned.fill(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              showCursor: false,
              enableInteractiveSelection: false,
              onChanged: (_) => onChanged(),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: const InputDecoration(
                filled: false,
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.navyDark,
      backgroundColor: AppColors.navySoft,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: active ? Colors.white : AppColors.textSecondary,
      ),
      showCheckmark: false,
      side: BorderSide.none,
    );
  }
}
