import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/bar_chart.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.home(),
      body: Obx(() {
        if (controller.walletC.isLoading.value ||
            controller.categoryC.isLoading.value ||
            controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Total Balance
        final double totalMainBalance = controller.walletC.mainWallets.fold(
          0,
          (sum, item) => sum + item.balance,
        );
        final double totalSavingsBalance = controller.walletC.savingsWallets
            .fold(0, (sum, item) => sum + item.balance);

        // Summary Trx
        double totalIncome = 0;
        double totalExpense = 0;

        // fltered trx
        for (var trx in controller.filteredSummaryTransactions) {
          if (trx.type == TransactionType.income) {
            totalIncome += trx.amount;
          } else if (trx.type == TransactionType.expense) {
            totalExpense += trx.amount;
          }
        }

        // Data Chart
        final savingsChartData = controller.getSavingsChartData(
          controller.walletC.savingsWallets,
        );
        final expenseChartData = controller.getExpenseChartData(
          controller.categoryC.expenseCategories,
          controller.filteredSummaryTransactions,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              // Summary Balance
              Row(
                children: [
                  // Summary Wallets (Main & Savings)
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 15,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Main Wallet
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  color: AppTheme.success,
                                  size: 20,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  Dictionary.totalMain,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Text(
                              FormatHelper.currencyFormatter.format(
                                totalMainBalance,
                              ),
                              style: AppTheme.monoTextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Divider(
                              color: Colors.black38,
                              thickness: 1,
                              height: 15,
                            ),

                            // Savings Wallets
                            Row(
                              children: [
                                Icon(
                                  Icons.savings,
                                  color: AppTheme.info,
                                  size: 15,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  Dictionary.totalSavings,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Text(
                              FormatHelper.currencyFormatter.format(
                                totalSavingsBalance,
                              ),
                              style: AppTheme.monoTextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Summary Trx (Income, Expense)
                  Expanded(
                    child: Column(
                      children: [
                        // Income
                        Card(
                          margin: EdgeInsets.only(bottom: 10, right: 10),
                          child: CardTrx(totalTrx: totalIncome),
                        ),
                        Card(
                          margin: EdgeInsets.only(right: 10),
                          child: CardTrx(
                            totalTrx: totalExpense,
                            isIncome: false,
                          ),
                        ),
                        // Expense
                      ],
                    ),
                  ),
                ],
              ),

              /// Summary Trx
              // Filter Summary (Today, This Week (7 days), This Month, Custom)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Dictionary.summary.toUpperCase(),
                      style: Theme.of(context).textTheme.displaySmall,
                    ),

                    // Dropdown Filter Date
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 3),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: controller.summaryDateFilter.value,
                          icon: const Icon(Icons.keyboard_arrow_down),
                          style: Theme.of(context).textTheme.bodyMedium,
                          onChanged: (String? newValue) async {
                            if (newValue == FilterRange.custom) {
                              // DateRangePicker, if CUSTOM
                              final DateTimeRange? picked =
                                  await showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime(2000),
                                    lastDate: DateTime(2100),
                                  );
                              if (picked != null) {
                                controller.setSummaryCustomDateRange(
                                  picked.start,
                                  picked.end,
                                );
                              }
                            } else if (newValue != null) {
                              controller.setSummaryDateFilter(newValue);
                            }
                          },
                          items: const [
                            DropdownMenuItem(
                              value: FilterRange.today,
                              child: Text(Dictionary.today),
                            ),
                            DropdownMenuItem(
                              value: FilterRange.thisWeek,
                              child: Text(Dictionary.sevenDays),
                            ),
                            DropdownMenuItem(
                              value: FilterRange.thisMonth,
                              child: Text(Dictionary.thisMonth),
                            ),
                            DropdownMenuItem(
                              value: FilterRange.allTime,
                              child: Text(Dictionary.allTime),
                            ),
                            DropdownMenuItem(
                              value: FilterRange.custom,
                              child: Text(Dictionary.customDate),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Chart Distribution (Expenses by Category, Savings Wallets)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Chart Expenses
                    if (expenseChartData.isNotEmpty) ...[
                      BarChartDistribution(
                        title: Dictionary.expenseChart,
                        totalAmount: FormatHelper.currencyFormatter.format(
                          totalExpense,
                        ),
                        amountPercentage: totalIncome > 0
                            ? (totalExpense / totalIncome * 100)
                                  .toStringAsFixed(1)
                            : null,
                        dataItems: expenseChartData,
                      ),
                    ] else ...[
                      const Center(child: Text(Dictionary.noCategory)),
                    ],
                    const SizedBox(height: 15),

                    // Chart Savings
                    if (savingsChartData.isNotEmpty) ...[
                      BarChartDistribution(
                        title: Dictionary.savingsChart,
                        totalAmount: FormatHelper.currencyFormatter.format(
                          totalSavingsBalance,
                        ),
                        dataItems: savingsChartData,
                      ),
                    ] else ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(Dictionary.noCategory),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // View Analytics & Trends
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Get.toNamed(RouteNames.summary),
                    icon: const Icon(Icons.analytics_outlined),
                    label: Text(Dictionary.analyticsTrends),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Budget Settings
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () => Get.toNamed(RouteNames.budgetSetting),
                    icon: const Icon(Icons.settings_suggest_outlined),
                    label: Text(Dictionary.budgetSetting),
                  ),
                ),
              ),

              // Export Report Button
              // Padding(
              //   padding: const EdgeInsets.symmetric(horizontal: 15),
              //   child: SizedBox(
              //     width: double.infinity,
              //     child: ElevatedButton.icon(
              //       onPressed: () => showDialog<void>(
              //         context: context,
              //         builder: (_) => ReportExportDialog(
              //           transactions: controller.trxC.allTransactions.toList(),
              //           savingsWalletIds: controller.walletC.savingsWallets
              //               .map((wallet) => wallet.id)
              //               .toSet(),
              //         ),
              //       ),
              //       icon: const Icon(Icons.file_download_outlined),
              //       label: Text(Dictionary.report),
              //     ),
              //   ),
              // ),
            ],
          ),
        );
      }),
    );
  }
}

class CardTrx extends StatelessWidget {
  const CardTrx({super.key, required this.totalTrx, this.isIncome = true});

  final double totalTrx;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isIncome ? Dictionary.income : Dictionary.expense,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: isIncome ? AppTheme.success : AppTheme.error,
                size: 15,
              ),
            ],
          ),
          Text(
            "+ ${FormatHelper.currencyFormatter.format(totalTrx)}",
            style: AppTheme.monoTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isIncome ? AppTheme.success : AppTheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
