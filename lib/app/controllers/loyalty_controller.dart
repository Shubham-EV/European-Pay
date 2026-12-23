import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../data/mock_loyalty_data.dart';
import '../data/models/loyalty_models.dart';

class LoyaltyController extends GetxController {
  final TextEditingController searchTextController = TextEditingController();
  final Rx<AppViewState> viewState = AppViewState.loading.obs;
  final Rx<LoyaltyWallet> wallet = MockLoyaltyData.initialWallet.obs;
  final RxList<LoyaltyTransaction> transactions = <LoyaltyTransaction>[].obs;
  final RxList<ReferralRecord> referrals = <ReferralRecord>[].obs;
  final Rx<TransactionCategory> selectedFilter = TransactionCategory.all.obs;
  final RxString searchQuery = ''.obs;
  final Rx<BillingCycle> billingCycle = BillingCycle.monthly.obs;
  final RxBool isUpdatingTier = false.obs;
  final RxString errorMessage = ''.obs;

  int _inviteCounter = 0;

  static const List<String> _demoFriends = [
    'Lucas Bernard',
    'Inès Petit',
    'Hugo Robert',
    'Chloé Richard',
  ];

  int get pendingReferralsCount => referrals.where((r) => !r.completed).length;

  int get earnedFromReferralsEup =>
      referrals.where((r) => r.completed).fold(0, (sum, r) => sum + r.rewardEup);

  String get premiumPriceLabel => billingCycle.value == BillingCycle.monthly
      ? '€4.99/mo'
      : '€49.90/yr';

  List<LoyaltyTransaction> get filteredTransactions {
    final query = searchQuery.value.trim().toLowerCase();
    return transactions.where((tx) {
      final matchesCat = selectedFilter.value == TransactionCategory.all ||
          tx.category == selectedFilter.value;
      final matchesQuery = query.isEmpty ||
          tx.title.toLowerCase().contains(query) ||
          tx.description.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    viewState.value = AppViewState.loading;
    await Future.delayed(const Duration(milliseconds: 500));
    wallet.value = MockLoyaltyData.initialWallet;
    transactions.assignAll(MockLoyaltyData.initialTransactions());
    referrals.assignAll(MockLoyaltyData.initialReferrals());
    selectedFilter.value = TransactionCategory.all;
    searchQuery.value = '';
    searchTextController.clear();
    errorMessage.value = '';
    viewState.value = AppViewState.loaded;
  }

  Future<void> refreshWallet() async {
    viewState.value = AppViewState.loading;
    await Future.delayed(const Duration(milliseconds: 550));
    errorMessage.value = '';
    viewState.value =
        wallet.value.availableEup == 0 && transactions.isEmpty
            ? AppViewState.empty
            : AppViewState.loaded;
  }

  void showLoadingState() => viewState.value = AppViewState.loading;

  void showLoadedState() {
    if (wallet.value.availableEup == 0 && transactions.isEmpty) {
      wallet.value = MockLoyaltyData.initialWallet;
      transactions.assignAll(MockLoyaltyData.initialTransactions());
      referrals.assignAll(MockLoyaltyData.initialReferrals());
    }
    errorMessage.value = '';
    viewState.value = AppViewState.loaded;
  }

  void showEmptyState() {
    wallet.value = MockLoyaltyData.emptyWallet;
    transactions.clear();
    referrals.clear();
    errorMessage.value = '';
    viewState.value = AppViewState.empty;
  }

  void showErrorState() {
    errorMessage.value =
        'Unable to reach European Pay rewards service. Check your connection and try again.';
    viewState.value = AppViewState.error;
  }

  void simulateMerchantPayment({double amountEuro = 50.0}) {
    final current = wallet.value;
    final rate = current.tier == MembershipTier.premium ? 0.03 : 0.01;
    final earnedEup = (amountEuro * rate * LoyaltyWallet.eupPerEuro).round();

    wallet.value = current.copyWith(
      availableEup: current.availableEup + earnedEup,
      thisMonthEup: current.thisMonthEup + earnedEup,
      lifetimeEarnedEup: current.lifetimeEarnedEup + earnedEup,
      streakDays: current.streakDays + 1,
      merchantSpendEuro: current.merchantSpendEuro + amountEuro,
      nextExpiryLabel:
          current.nextExpiryLabel.isEmpty ? 'Dec 2027' : current.nextExpiryLabel,
    );

    transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'tx-pay-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Boulangerie Saint-Michel',
        description:
            '${current.cashbackRateLabel} cashback on ${MoneyFormat.euro(amountEuro)} QR payment.',
        eupAmount: earnedEup,
        category: TransactionCategory.cashback,
        groupLabel: 'Today',
        expiryLabel: 'Exp Dec 2027',
      ),
    );
    viewState.value = AppViewState.loaded;
  }

  void simulateReferralBonus() {
    final friendName = _demoFriends[_inviteCounter % _demoFriends.length];
    _inviteCounter++;

    final pendingIndex = referrals.indexWhere((r) => !r.completed);
    final creditedName =
        pendingIndex >= 0 ? referrals[pendingIndex].friendName : friendName;

    if (pendingIndex >= 0) {
      final old = referrals[pendingIndex];
      referrals[pendingIndex] = ReferralRecord(
        id: old.id,
        friendName: old.friendName,
        statusLabel: 'Completed 1st payment',
        completed: true,
        rewardEup: old.rewardEup,
      );
    } else {
      referrals.insert(
        0,
        ReferralRecord(
          id: 'ref-${DateTime.now().millisecondsSinceEpoch}',
          friendName: friendName,
          statusLabel: 'Completed 1st payment',
          completed: true,
          rewardEup: 500,
        ),
      );
    }

    final current = wallet.value;
    wallet.value = current.copyWith(
      availableEup: current.availableEup + 500,
      thisMonthEup: current.thisMonthEup + 500,
      lifetimeEarnedEup: current.lifetimeEarnedEup + 500,
      nextExpiryLabel:
          current.nextExpiryLabel.isEmpty ? 'Dec 2027' : current.nextExpiryLabel,
    );

    transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'tx-ref-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Referral Bonus',
        description: '$creditedName completed their first QR payment.',
        eupAmount: 500,
        category: TransactionCategory.referral,
        groupLabel: 'Today',
        expiryLabel: 'Exp Dec 2027',
      ),
    );
    viewState.value = AppViewState.loaded;
  }

  void applyWithdrawal({required int amountEup, required BankAccount bank}) {
    final current = wallet.value;
    wallet.value = current.copyWith(
      availableEup: current.availableEup - amountEup,
      lifetimeRedeemedEup: current.lifetimeRedeemedEup + amountEup,
      termsAccepted: true,
    );

    transactions.insert(
      0,
      LoyaltyTransaction(
        id: 'tx-wd-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Bank Withdrawal',
        description: 'SEPA transfer to ${bank.bankName} (${bank.maskedIban}).',
        eupAmount: -amountEup,
        category: TransactionCategory.withdrawals,
        groupLabel: 'Today',
      ),
    );
  }

  Future<bool> switchTier(MembershipTier target) async {
    if (wallet.value.tier == target) return false;
    isUpdatingTier.value = true;
    await Future.delayed(const Duration(milliseconds: 650));
    wallet.value = wallet.value.copyWith(tier: target);
    isUpdatingTier.value = false;
    return true;
  }

  void setBillingCycle(BillingCycle cycle) => billingCycle.value = cycle;

  void setFilter(TransactionCategory category) => selectedFilter.value = category;

  void setSearchQuery(String query) => searchQuery.value = query;

  void resetFilters() {
    selectedFilter.value = TransactionCategory.all;
    searchQuery.value = '';
    searchTextController.clear();
  }

  Future<void> copyText(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
