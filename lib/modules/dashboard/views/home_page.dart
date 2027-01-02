import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/chart/bar_chart.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
        for (var trx in controller.filteredSummaryTransactions) {
          if (trx.type == TransactionType.income) {
            totalIncome += trx.amount;
          } else if (trx.type == TransactionType.expense) {
            totalExpense += trx.amount;
          }
        }

        // Savings Chart
        final savingsChartData = controller.getSavingsChartData(
          controller.walletC.savingsWallets,
        );

        // Monthly Budget Data
        final currentMonth = DateTime(
          DateTime.now().year,
          DateTime.now().month,
        );
        final double monthlyExpense = controller.monthExpense(currentMonth);
        final double overallBudget =
            controller.categoryC.overallMonthlyBudget.value;
        final List<CategoryTransaction> budgetedCategories = controller
            .categoryC
            .expenseCategories
            .where((cat) => (cat.monthlyLimit ?? 0) > 0)
            .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Summary Balance
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Summary Wallets (Main & Savings)
                  Expanded(
                    child: Card(
                      margin: const EdgeInsets.only(left: 0, right: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Main Wallet
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  color: Theme.of(context).colorScheme.tertiary,
                                  size: 20,
                                ),
                                const SizedBox(width: 5),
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
                            const Divider(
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
                                const SizedBox(width: 5),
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
                        Card(
                          margin: const EdgeInsets.only(bottom: 5),
                          child: CardTrx(totalTrx: totalIncome),
                        ),
                        Card(
                          margin: const EdgeInsets.only(top: 5),
                          child: CardTrx(
                            totalTrx: totalExpense,
                            isIncome: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 2. Header Summary + CTA Analytics & Trends
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    Dictionary.summary.toUpperCase(),
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      side: const BorderSide(color: Colors.black, width: 3),
                    ),
                    onPressed: () => Get.toNamed(RouteNames.summary),
                    icon: const Icon(Icons.analytics_outlined, size: 18),
                    label: Text(
                      Dictionary.analyticsTrends.toUpperCase(),
                      style: AppTheme.monoTextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 3. Monthly Budget Card (Clickable -> Set Budget)
              _buildMonthlyBudgetCard(
                context,
                spent: monthlyExpense,
                budget: overallBudget,
                budgetedCategories: budgetedCategories,
              ),
              const SizedBox(height: 15),

              // 4. Chart Savings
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
                  child: Center(child: Text(Dictionary.noCategory)),
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  /// Monthly Budget.
  Widget _buildMonthlyBudgetCard(
    BuildContext context, {
    required double spent,
    required double budget,
    required List<CategoryTransaction> budgetedCategories,
  }) {
    final bool hasBudget = budget > 0;
    final double ratio = hasBudget ? (spent / budget) : 0.0;
    final int percent = (ratio * 100).round();
    final bool isWarning = ratio >= 0.85;
    final Color barColor = isWarning
        ? Theme.of(context).colorScheme.error
        : Colors.black;
    final isNegative = spent < 0;
    final isOverlimit = isNegative || (hasBudget && spent > budget);

    return InkWell(
      onTap: () => Get.toNamed(RouteNames.budgetSetting),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Dictionary.overallMonthlyBudget.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: Row(
                    children: [
                      Text(Dictionary.detailBtn),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Total Spent / Overall Budget
            RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: AppTheme.monoTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isOverlimit
                      ? Theme.of(context).colorScheme.error
                      : Colors.black,
                ),
                children: [
                  TextSpan(text: FormatHelper.currencyFormatter.format(spent)),
                  TextSpan(
                    text: ' / ${FormatHelper.currencyFormatter.format(budget)}',
                    style: AppTheme.monoTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Overall Progress Bar
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black, width: 3),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                        child: ColoredBox(
                          color: barColor,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  hasBudget ? '$percent%' : '—',
                  style: AppTheme.monoTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: barColor,
                  ),
                ),
              ],
            ),

            // Category Budget List
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.black, width: 2)),
              ),
              child: budgetedCategories.isEmpty
                  ? Text(
                      Dictionary.notSetBudget,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    )
                  : Column(
                      children: budgetedCategories.map((category) {
                        final double catSpent = controller.categoryC
                            .spentThisMonth(category.id);
                        final double catLimit = category.monthlyLimit ?? 0;
                        final double catRatio = catLimit > 0
                            ? (catSpent / catLimit)
                            : 0.0;
                        final bool isCatOver = catSpent > catLimit;
                        final bool isCatNear = catRatio >= 0.9;
                        final Color catBarColor = (isCatOver || isCatNear)
                            ? Theme.of(context).colorScheme.error
                            : Colors.black;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      category.name.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    '${FormatHelper.currencyFormatter.format(catSpent)} / ${FormatHelper.currencyFormatter.format(catLimit)}',
                                    style: AppTheme.monoTextStyle(
                                      fontSize: 12,
                                      fontWeight: isCatOver
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: isCatOver
                                          ? Theme.of(context).colorScheme.error
                                          : Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Container(
                                height: 8,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 2,
                                  ),
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: catRatio
                                        .clamp(0.0, 1.0)
                                        .toDouble(),
                                    child: ColoredBox(
                                      color: catBarColor,
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardTrx extends StatelessWidget {
  const CardTrx({super.key, required this.totalTrx, this.isIncome = true});

  final double totalTrx;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final prefix = isIncome ? '+ ' : '- ';
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isIncome ? Dictionary.moneyIn : Dictionary.moneyOut,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: isIncome
                    ? Theme.of(context).colorScheme.tertiary
                    : Theme.of(context).colorScheme.error,
                size: 15,
              ),
            ],
          ),
          Text(
            '$prefix${FormatHelper.currencyFormatter.format(totalTrx)}',
            style: AppTheme.monoTextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isIncome
                  ? Theme.of(context).colorScheme.tertiary
                  : Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
