import 'package:atur_dompet/core/services/home_widget_service.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/categories/controllers/category_controller.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show WidgetsBinding;
import 'package:get/get.dart';

class MonthlyTotal {
  final DateTime month;
  final double income;
  final double expense;

  const MonthlyTotal({
    required this.month,
    required this.income,
    required this.expense,
  });
}

class HomeController extends GetxController {
  final WalletController walletC = Get.find<WalletController>();
  final CategoryController categoryC = Get.find<CategoryController>();
  final TransactionController trxC = Get.find<TransactionController>();

  var isLoading = false.obs;
  final breakdownTab = true.obs;
  final moneyOutSelected = true.obs;
  final selectedMonth = DateTime(DateTime.now().year, DateTime.now().month).obs;

  @override
  void onInit() {
    super.onInit();
    everAll([
      walletC.mainWallets,
      walletC.savingsWallets,
      trxC.allTransactions,
      walletC.isLoading,
      trxC.isLoading,
    ], (_) => _syncWidget());
  }

  @override
  void onReady() {
    super.onReady();
    // Data bisa saja sudah termuat sebelum listener di atas terpasang.
    _syncWidget();
    // Tunggu transisi halaman selesai sebelum membuka halaman lain.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => HomeWidgetService.openPending(),
    );
  }

  void _syncWidget() {
    if (walletC.isLoading.value || trxC.isLoading.value) return;
    // Jangan kirim Rp 0 kalau data belum ada atau gagal dimuat.
    if (walletC.mainWallets.isEmpty && walletC.savingsWallets.isEmpty) return;
    debugPrint('Sinkron widget');
    final now = DateTime.now();
    HomeWidgetService.update(
      main: calculateTotalBalance(walletC.mainWallets),
      savings: calculateTotalBalance(walletC.savingsWallets),
      income: monthIncome(now),
      expense: monthExpense(now),
    );
  }

  void setBreakdownTab(bool value) => breakdownTab.value = value;
  void setMoneySide(bool value) => moneyOutSelected.value = value;

  void goToPreviousMonth() {
    selectedMonth.value = DateTime(
      selectedMonth.value.year,
      selectedMonth.value.month - 1,
    );
  }

  void goToNextMonth() {
    final now = DateTime.now();
    final next = DateTime(
      selectedMonth.value.year,
      selectedMonth.value.month + 1,
    );
    if (!next.isAfter(DateTime(now.year, now.month))) {
      selectedMonth.value = next;
    }
  }

  List<Transaction> transactionsForMonth(DateTime month) => trxC.allTransactions
      .where(
        (trx) =>
            trx.transactionDate.year == month.year &&
            trx.transactionDate.month == month.month,
      )
      .toList();

  double monthIncome(DateTime month) => transactionsForMonth(month)
      .where((trx) => trx.type == TransactionType.income)
      .fold(0.0, (sum, trx) => sum + trx.amount);

  double monthExpense(DateTime month) => transactionsForMonth(month)
      .where((trx) => trx.type == TransactionType.expense)
      .fold(0.0, (sum, trx) => sum + trx.amount);

  List<CategoryChartItem> get breakdownChartData {
    final transactions = transactionsForMonth(selectedMonth.value);
    return moneyOutSelected.value
        ? getExpenseChartData(categoryC.expenseCategories, transactions)
        : getIncomeChartData(categoryC.incomeCategories, transactions);
  }

  double get budgetUsedPercentage {
    final budget = categoryC.overallMonthlyBudget.value;
    if (budget <= 0) return 0;
    return monthExpense(selectedMonth.value) / budget;
  }

  List<MonthlyTotal> get trendMonths => List.generate(3, (index) {
    final month = DateTime(
      selectedMonth.value.year,
      selectedMonth.value.month - (2 - index),
    );
    return MonthlyTotal(
      month: month,
      income: monthIncome(month),
      expense: monthExpense(month),
    );
  });

  double get comparisonDifference {
    final current = selectedMonth.value;
    final previous = DateTime(current.year, current.month - 1);

    return moneyOutSelected.value
        ? monthExpense(current) - monthExpense(previous)
        : monthIncome(current) - monthIncome(previous);
  }

  bool get isComparisonIncrease => comparisonDifference >= 0;

  String get comparisonInsightText {
    final label = moneyOutSelected.value
        ? Dictionary.expenses
        : Dictionary.income;
    final direction = isComparisonIncrease
        ? Dictionary.increase
        : Dictionary.decrease;

    return '$label $direction ${FormatHelper.currencyFormatter.format(comparisonDifference.abs())} compared to previous month';
  }

  // Filter
  var summaryDateFilter = FilterRange.thisMonth.obs;
  var customStartDate = DateTime.now().obs;
  var customEndDate = DateTime.now().obs;

  void setSummaryDateFilter(String filter) {
    summaryDateFilter.value = filter;
  }

  void setSummaryCustomDateRange(DateTime start, DateTime end) {
    customStartDate.value = start;
    customEndDate.value = end;
    summaryDateFilter.value = FilterRange.custom;
  }

  // Summary Transactions
  List<Transaction> get filteredSummaryTransactions {
    final startDate = customStartDate.value;
    final endDate = customEndDate.value;
    final allTrx = trxC.allTransactions;

    return allTrx.where((trx) {
      final date = trx.transactionDate;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      switch (summaryDateFilter.value) {
        case FilterRange.today:
          final trxDay = DateTime(date.year, date.month, date.day);
          return trxDay.isAtSameMomentAs(today);
        case FilterRange.thisWeek:
          final sevenDaysAgo = today.subtract(const Duration(days: 7));
          return date.isAfter(sevenDaysAgo) ||
              date.isAtSameMomentAs(sevenDaysAgo);
        case FilterRange.thisMonth:
          return date.year == now.year && date.month == now.month;
        case FilterRange.custom:
          final start = DateTime(
            startDate.year,
            startDate.month,
            startDate.day,
          );
          final end = DateTime(
            endDate.year,
            endDate.month,
            endDate.day,
            23,
            59,
            59,
          );
          return (date.isAfter(start) || date.isAtSameMomentAs(start)) &&
              (date.isBefore(end) || date.isAtSameMomentAs(end));
        case FilterRange.allTime:
        default:
          return true;
      }
    }).toList();
  }

  // Total Balance
  double calculateTotalBalance(List<Wallet> wallets) {
    return wallets.fold(0, (sum, wallet) => sum + wallet.balance);
  }

  // Wallet to Chart
  List<CategoryChartItem> getSavingsChartData(List<Wallet> wallets) {
    if (wallets.isEmpty) return [];
    double totalBalance = calculateTotalBalance(wallets);
    if (totalBalance == 0) return [];

    return wallets.map((wallet) {
      final double percentage = (wallet.balance / totalBalance) * 100;

      return CategoryChartItem(
        categoryName: wallet.name,
        percentage: percentage.round(),
        amount: wallet.balance,
        segmentColor: CategoryHelper.hexToColor(wallet.color),
      );
    }).toList();
  }

  List<CategoryChartItem> getIncomeChartData(
    List<CategoryTransaction> categories,
    List<Transaction> transactions,
  ) {
    if (categories.isEmpty || transactions.isEmpty) return [];
    final totals = <String, double>{};
    var totalIncome = 0.0;

    for (final trx in transactions) {
      if (trx.type == TransactionType.income && trx.categoryId != null) {
        totals[trx.categoryId!] = (totals[trx.categoryId!] ?? 0) + trx.amount;
        totalIncome += trx.amount;
      }
    }
    if (totalIncome == 0) return [];

    final items =
        categories.where((category) => (totals[category.id] ?? 0) > 0).map((
          category,
        ) {
          final amount = totals[category.id]!;
          return CategoryChartItem(
            categoryName: category.name,
            percentage: ((amount / totalIncome) * 100).round(),
            amount: amount,
            segmentColor: CategoryHelper.hexToColor(category.color),
            icon: category.icon, // <-- Tambahkan ini
          );
        }).toList()..sort((a, b) => b.percentage.compareTo(a.percentage));
    return items;
  }

  // Expense to Chart
  List<CategoryChartItem> getExpenseChartData(
    List<CategoryTransaction> categories,
    List<Transaction> transactions,
  ) {
    if (categories.isEmpty || transactions.isEmpty) return [];

    Map<String, double> categoryTotals = {};
    double totalExpenseAmount = 0;

    // Hitung total pengeluaran per kategori
    for (var trx in transactions) {
      if (trx.type == TransactionType.expense &&
          trx.categoryId != null &&
          trx.categoryId!.isNotEmpty) {
        categoryTotals[trx.categoryId!] =
            (categoryTotals[trx.categoryId!] ?? 0) + trx.amount;
        totalExpenseAmount += trx.amount;
      }
    }

    if (totalExpenseAmount == 0) return [];

    List<CategoryChartItem> chartItems = [];

    // Nominal per category
    for (var category in categories) {
      final amount = categoryTotals[category.id] ?? 0;

      if (amount > 0) {
        final percentage = ((amount / totalExpenseAmount) * 100).round();

        chartItems.add(
          CategoryChartItem(
            categoryName: category.name,
            percentage: percentage,
            amount: amount,
            segmentColor: CategoryHelper.hexToColor(category.color),
            icon: category.icon,
          ),
        );
      }
    }
    chartItems.sort((a, b) => b.percentage.compareTo(a.percentage));
    return chartItems;
  }
}
