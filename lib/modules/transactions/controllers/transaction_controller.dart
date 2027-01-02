import 'dart:developer';

import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/core/repositories/transaction_repository.dart';
import 'package:atur_dompet/modules/categories/controllers/category_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class TransactionController extends GetxController {
  final TransactionRepository _repository = TransactionRepository();

  final WalletController _walletC = Get.find<WalletController>();
  final CategoryController _categoryC = Get.find<CategoryController>();

  var allTransactions = <Transaction>[].obs;
  var isLoading = false.obs;
  // Filter State
  var searchQuery = ''.obs;
  final TextEditingController searchTextController = TextEditingController();
  var selectedFilter = Dictionary.all.obs;
  var selectedCategoryFilter = ''.obs;
  var selectedDateFilter = FilterRange.allTime.obs;
  var customStartDate = DateTime.now().obs;
  var customEndDate = DateTime.now().obs;

  // FORM
  var isEditMode = false.obs;
  var editingTransactionId = ''.obs;

  var formType = TransactionType.expense.obs; // 'INCOME', 'EXPENSE', 'TRANSFER'
  var amountController = TextEditingController();
  var noteController = TextEditingController();
  var titleController = TextEditingController();

  var selectedWalletId = ''.obs;
  var selectedDestinationWalletId = ''.obs;
  var selectedCategoryId = ''.obs;
  var selectedDate = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  @override
  void onClose() {
    amountController.dispose();
    noteController.dispose();
    titleController.dispose();
    searchTextController.dispose();
    super.onClose();
  }

  // Getter
  List<Wallet> get availableWallets {
    if (formType.value == TransactionType.expense) {
      return _walletC.mainWallets; // Only main wallet
    } else {
      // Income & Transfer from all wallet
      return [..._walletC.mainWallets, ..._walletC.savingsWallets];
    }
  }

  // Getter Categories
  List<CategoryTransaction> get allCategories {
    return [
      ..._categoryC.expenseCategories,
      ..._categoryC.incomeCategories,
      ..._categoryC.transferCategories,
    ];
  }

  RxList<CategoryTransaction> get availableCategories {
    if (formType.value == TransactionType.transfer) {
      return _categoryC.transferCategories;
    } else if (formType.value == TransactionType.expense) {
      return _categoryC.expenseCategories;
    } else {
      return _categoryC.incomeCategories;
    }
  }

  // Getter Filter Categories
  List<CategoryTransaction> get filterCategories {
    if (selectedFilter.value == Dictionary.income) {
      return _categoryC.incomeCategories;
    } else if (selectedFilter.value == Dictionary.expense) {
      return _categoryC.expenseCategories;
    } else if (selectedFilter.value == Dictionary.transfer) {
      return _categoryC.transferCategories;
    } else {
      // All, merge all categories
      return [
        ..._categoryC.expenseCategories,
        ..._categoryC.incomeCategories,
        ..._categoryC.transferCategories,
      ];
    }
  }

  // Getter Wallet Name
  String getWalletName(String? walletId) {
    if (walletId == null || walletId.isEmpty) return '';
    final allWallets = [..._walletC.mainWallets, ..._walletC.savingsWallets];
    final wallet = allWallets.firstWhereOrNull((w) => w.id == walletId);
    return wallet?.name ?? '';
  }

  // Get Transactions (TRX-04)
  Future<void> fetchTransactions() async {
    isLoading.value = true;

    try {
      final data = await _repository.getTransactions();
      allTransactions.value = data;
    } catch (e) {
      CustomNotification.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Setter Search Query
  void setSearchQuery(String query) => searchQuery.value = query;

  void clearSearchQuery() {
    searchTextController.clear();
    searchQuery.value = '';
  }

  bool get hasActiveFilter =>
      searchQuery.value.isNotEmpty ||
      selectedFilter.value != Dictionary.all ||
      selectedCategoryFilter.value.isNotEmpty ||
      selectedDateFilter.value != FilterRange.allTime;

  void resetFilters() {
    clearSearchQuery();
    selectedFilter.value = Dictionary.all;
    selectedCategoryFilter.value = '';
    selectedDateFilter.value = FilterRange.allTime;
  }

  // Setter Selected Filter
  void setSelectedFilter(String filter) {
    selectedFilter.value = filter;
    selectedCategoryFilter.value = '';
  }

  // Setter Selected Date Filter
  void setDateFilter(String filter) => selectedDateFilter.value = filter;

  void setCustomDateRange(DateTime start, DateTime end) {
    customStartDate.value = start;
    customEndDate.value = end;
    selectedDateFilter.value = FilterRange.custom;
  }

  // Setter Category Filter
  void setCategoryFilter(String categoryId) =>
      selectedCategoryFilter.value = categoryId;

  // Getter Filtered Transactions
  List<Transaction> get filteredTransactions {
    List<Transaction> filtered = allTransactions.where((trx) {
      // 1. Filter by Type
      bool matchType = true;
      if (selectedFilter.value == Dictionary.income) {
        matchType = trx.type == TransactionType.income;
      } else if (selectedFilter.value == Dictionary.expense) {
        matchType = trx.type == TransactionType.expense;
      } else if (selectedFilter.value == Dictionary.transfer) {
        matchType = trx.type == TransactionType.transfer;
      }

      // 2. Filter by Search Query
      bool matchSearch = true;
      if (searchQuery.value.isNotEmpty) {
        final query = searchQuery.value.toLowerCase();
        final title = trx.title.toLowerCase();
        final note = trx.note?.toLowerCase() ?? '';
        matchSearch = note.contains(query) || title.contains(query);
      }

      // 3. Filter by Date
      bool matchDate = true;
      final date = trx.transactionDate;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      switch (selectedDateFilter.value) {
        case FilterRange.today:
          final trxDay = DateTime(date.year, date.month, date.day);
          matchDate = trxDay.isAtSameMomentAs(today);
          break;
        case FilterRange.thisWeek:
          final sevenDaysAgo = today.subtract(const Duration(days: 7));
          matchDate =
              date.isAfter(sevenDaysAgo) || date.isAtSameMomentAs(sevenDaysAgo);
          break;
        case FilterRange.thisMonth:
          matchDate = date.year == now.year && date.month == now.month;
          break;
        case FilterRange.custom:
          // 00:00:00 - 23:59:59
          final start = DateTime(
            customStartDate.value.year,
            customStartDate.value.month,
            customStartDate.value.day,
          );
          final end = DateTime(
            customEndDate.value.year,
            customEndDate.value.month,
            customEndDate.value.day,
            23,
            59,
            59,
          );

          matchDate =
              (date.isAfter(start) || date.isAtSameMomentAs(start)) &&
              (date.isBefore(end) || date.isAtSameMomentAs(end));
          break;
        case FilterRange.allTime:
        default:
          matchDate = true;
          break;
      }

      // 4. FILTER BY CATEGORY
      bool matchCategory = true;
      if (selectedCategoryFilter.value.isNotEmpty) {
        matchCategory = trx.categoryId == selectedCategoryFilter.value;
      }

      return matchType && matchSearch && matchDate && matchCategory;
    }).toList();

    filtered.sort((a, b) => b.transactionDate.compareTo(a.transactionDate));
    return filtered;
  }

  // GETTER: Group by Date (TODAY, YESTERDAY, dsb)
  // GETTER: Group by Date (TODAY, YESTERDAY, dsb)
  Map<String, List<Transaction>> get groupedTransactions =>
      groupByDate(filteredTransactions);

  Map<String, List<Transaction>> groupByDate(List<Transaction> transactions) {
    final Map<String, List<Transaction>> groups = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (final trx in transactions) {
      final date = trx.transactionDate;
      final trxDay = DateTime(date.year, date.month, date.day);

      final String groupKey;
      if (trxDay == today) {
        groupKey = FilterRange.today;
      } else if (trxDay == yesterday) {
        groupKey = 'YESTERDAY';
      } else {
        groupKey = DateFormat('dd MMM yyyy').format(date).toUpperCase();
      }

      groups.putIfAbsent(groupKey, () => []).add(trx);
    }

    return groups;
  }

  // Transaksi asli saat mode edit, untuk pratinjau saldo
  Transaction? originalTransaction;

  /// Perubahan saldo per dompet jika form disimpan.
  Map<String, double> balanceChanges(double amount) {
    final changes = <String, double>{};

    void apply(String type, String source, String? target, double value) {
      if (source.isEmpty) return;
      final sign = type == TransactionType.income ? 1 : -1;
      changes[source] = (changes[source] ?? 0) + sign * value;
      if (type == TransactionType.transfer && (target ?? '').isNotEmpty) {
        changes[target!] = (changes[target] ?? 0) + value;
      }
    }

    // Mode edit: batalkan dulu efek transaksi lama
    final old = originalTransaction;
    if (old != null) {
      apply(old.type, old.walletId, old.destinationWalletId, -old.amount);
    }
    apply(
      formType.value,
      selectedWalletId.value,
      selectedDestinationWalletId.value,
      amount,
    );
    return changes;
  }

  // INIT FORM
  void initForm({
    Transaction? trx,
    String? initialType,
    String? initialWalletId,
    String? initialDestinationWalletId,
  }) {
    originalTransaction = trx;
    if (trx != null) {
      isEditMode.value = true;
      editingTransactionId.value = trx.id;
      formType.value = trx.type;
      amountController.text = trx.amount.toInt().toString();
      noteController.text = trx.note ?? '';
      titleController.text = trx.title;
      selectedWalletId.value = trx.walletId;
      selectedDestinationWalletId.value = trx.destinationWalletId ?? '';
      selectedCategoryId.value = trx.categoryId ?? '';
      selectedDate.value = trx.transactionDate;
    } else {
      isEditMode.value = false;
      editingTransactionId.value = '';
      formType.value = initialType ?? TransactionType.expense;
      amountController.clear();
      noteController.clear();
      titleController.clear();
      selectedWalletId.value = initialWalletId ?? '';
      selectedDestinationWalletId.value = initialDestinationWalletId ?? '';
      selectedCategoryId.value = '';
      selectedDate.value = DateTime.now();
    }
  }

  // Submit Transaction (TRX-01, TRX-02, TRX-03)
  Future<void> submitTransaction() async {
    /// Validate
    // Delete extra characters
    final rawAmount = amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(rawAmount) ?? 0;

    if (amount <= 0 || selectedWalletId.isEmpty) {
      CustomNotification.showError(Dictionary.failAddTransaction);
      return;
    }

    if (formType.value == TransactionType.transfer &&
        selectedWalletId.value == selectedDestinationWalletId.value) {
      CustomNotification.showError(Dictionary.failSameSourceFund);
      return;
    }

    if (formType.value != TransactionType.transfer &&
        selectedCategoryId.isEmpty) {
      CustomNotification.showError(Dictionary.failSelectCategory);
      return;
    }

    if (isEditMode.value) {
      await updateTransaction(
        transactionId: editingTransactionId.value,
        walletId: selectedWalletId.value,
        destinationWalletId: formType.value == TransactionType.transfer
            ? selectedDestinationWalletId.value
            : null,
        categoryId: selectedCategoryId.value,
        type: formType.value,
        amount: amount,
        note: noteController.text,
        title: titleController.text,
        date: selectedDate.value,
      );
    } else {
      await _executeTransaction(
        walletId: selectedWalletId.value,
        destinationWalletId: formType.value == TransactionType.transfer
            ? selectedDestinationWalletId.value
            : null,
        categoryId: selectedCategoryId.value,
        type: formType.value,
        amount: amount,
        note: noteController.text,
        title: titleController.text,
        date: selectedDate.value,
      );
    }
  }

  // Execute Transaction (TRX-01, TRX-02, TRX-03)
  Future<bool> _executeTransaction({
    required String walletId,
    String? destinationWalletId,
    String? categoryId,
    required String type,
    required double amount,
    String? note,
    String? title,
    required DateTime date,
  }) async {
    isLoading.value = true;
    try {
      await _repository.recordTransaction(
        walletId: walletId,
        destinationWalletId: destinationWalletId,
        categoryId: categoryId,
        type: type,
        amount: amount,
        note: note,
        title: title,
        date: date,
      );

      await _walletC.fetchWallets();
      await fetchTransactions();
      Get.back();

      CustomNotification.showSuccess(Dictionary.succAddTransaction);
      return true;
    } catch (e) {
      debugPrint('Error Execute Transaction: $e');
      log('Error Execute Transaction: $e');
      CustomNotification.showError(Dictionary.failAddTransaction);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Update Transaction (TRX-05)
  Future<bool> updateTransaction({
    required String transactionId,
    required String walletId,
    String? destinationWalletId,
    String? categoryId,
    required String type,
    required double amount,
    String? note,
    String? title,
    required DateTime date,
  }) async {
    isLoading.value = true;

    try {
      await _repository.updateTransaction(
        transactionId,
        walletId: walletId,
        destinationWalletId: destinationWalletId,
        categoryId: categoryId,
        type: type,
        amount: amount,
        note: note,
        title: title,
        date: date,
      );

      await _walletC.fetchWallets();
      await fetchTransactions();
      Get.back();

      CustomNotification.showSuccess(Dictionary.succUpdateTransaction);
      return true;
    } catch (e) {
      CustomNotification.showError(Dictionary.failUpdateTransaction);
      isLoading.value = false;

      return false;
    }
  }

  // Delete Transaction (TRX-06)
  Future<bool> deleteTransaction(String transactionId) async {
    isLoading.value = true;

    try {
      await _repository.deleteTransaction(transactionId);

      await _walletC.fetchWallets();
      await fetchTransactions();
      Get.back();

      CustomNotification.showSuccess(Dictionary.succDelTransaction);
      return true;
    } catch (e) {
      CustomNotification.showError(Dictionary.failDelTransaction);
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
