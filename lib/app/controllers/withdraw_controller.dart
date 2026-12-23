import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/mock_loyalty_data.dart';
import '../data/models/loyalty_models.dart';
import 'loyalty_controller.dart';

class WithdrawController extends GetxController {
  WithdrawController(this._loyaltyController);

  final LoyaltyController _loyaltyController;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController pinController = TextEditingController();

  final Rx<WithdrawUnit> unit = WithdrawUnit.eup.obs;
  final Rx<WithdrawStep> step = WithdrawStep.form.obs;
  final RxInt selectedBankIndex = 0.obs;
  final RxBool termsChecked = false.obs;
  final RxBool simulatePayoutError = false.obs;
  final RxString formError = ''.obs;
  final RxString pinError = ''.obs;
  final RxInt pendingAmountEup = 0.obs;

  List<BankAccount> get bankAccounts => MockLoyaltyData.bankAccounts;
  BankAccount get selectedBank => bankAccounts[selectedBankIndex.value];

  void resetFlow() {
    step.value = WithdrawStep.form;
    unit.value = WithdrawUnit.eup;
    termsChecked.value = _loyaltyController.wallet.value.termsAccepted;
    formError.value = '';
    pinError.value = '';
    simulatePayoutError.value = false;
    pinController.clear();
    final available = _loyaltyController.wallet.value.availableEup;
    amountController.text = available > 0 ? available.toString() : '';
    pendingAmountEup.value = available;
  }

  void switchUnit(WithdrawUnit nextUnit) {
    if (unit.value == nextUnit) return;
    final parsed = _parseToEup(amountController.text);
    unit.value = nextUnit;
    if (parsed != null && parsed > 0) {
      amountController.text = nextUnit == WithdrawUnit.eup
          ? parsed.toString()
          : (parsed / LoyaltyWallet.eupPerEuro).toStringAsFixed(2);
    }
    formError.value = '';
  }

  void applyPreset(double fraction) {
    final eup = (_loyaltyController.wallet.value.availableEup * fraction).floor();
    amountController.text = unit.value == WithdrawUnit.eup
        ? eup.toString()
        : (eup / LoyaltyWallet.eupPerEuro).toStringAsFixed(2);
    pendingAmountEup.value = eup;
    formError.value = '';
  }

  void onAmountChanged(String raw) {
    pendingAmountEup.value = _parseToEup(raw) ?? 0;
    if (formError.value.isNotEmpty) formError.value = '';
  }

  int? _parseToEup(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value.isNaN || value.isInfinite) return null;
    if (unit.value == WithdrawUnit.eup) {
      return value == value.roundToDouble() ? value.round() : null;
    }
    return (value * LoyaltyWallet.eupPerEuro).round();
  }

  void continueToPin() {
    final raw = amountController.text.trim();
    if (raw.isEmpty) {
      formError.value = 'Please enter a withdrawal amount.';
      return;
    }

    final eup = _parseToEup(raw);
    if (eup == null || eup <= 0) {
      formError.value = unit.value == WithdrawUnit.eup
          ? 'Enter a valid whole number of EUP points.'
          : 'Enter a valid euro amount (for example 5.00).';
      return;
    }

    final available = _loyaltyController.wallet.value.availableEup;
    if (eup < MockLoyaltyData.minWithdrawalEup) {
      formError.value = 'Minimum withdrawal is 100 EUP (€1.00).';
      return;
    }
    if (eup > available) {
      formError.value =
          'Amount exceeds your available balance (${MoneyFormat.eup(available)}).';
      return;
    }
    if (!termsChecked.value) {
      formError.value = 'Please accept the Programme Terms to continue.';
      return;
    }

    pendingAmountEup.value = eup;
    formError.value = '';
    pinError.value = '';
    pinController.clear();
    step.value = WithdrawStep.pin;
  }

  Future<void> confirmPin() async {
    final pin = pinController.text.trim();
    if (pin.length != 6 || !RegExp(r'^\d{6}$').hasMatch(pin)) {
      pinError.value = 'Enter your 6-digit numeric payment PIN.';
      return;
    }
    if (pin != MockLoyaltyData.demoPin) {
      pinError.value = 'Incorrect PIN. Demo PIN is 123456.';
      return;
    }

    pinError.value = '';
    step.value = WithdrawStep.processing;
    await Future.delayed(const Duration(milliseconds: 950));

    if (simulatePayoutError.value) {
      step.value = WithdrawStep.error;
      return;
    }

    _loyaltyController.applyWithdrawal(
      amountEup: pendingAmountEup.value,
      bank: selectedBank,
    );
    step.value = WithdrawStep.success;
  }

  void backToForm() {
    step.value = WithdrawStep.form;
    pinError.value = '';
  }

  void retryFromError() {
    simulatePayoutError.value = false;
    confirmPin();
  }

  @override
  void onClose() {
    amountController.dispose();
    pinController.dispose();
    super.onClose();
  }
}
