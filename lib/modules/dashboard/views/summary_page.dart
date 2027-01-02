import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/chart/category_table.dart';
import 'package:atur_dompet/core/components/chart/monthly_trend_chart.dart';
import 'package:atur_dompet/core/components/chart/pie_chart_distribution.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:atur_dompet/modules/dashboard/views/components/money_card.dart';
import 'package:atur_dompet/modules/dashboard/views/components/month_navigator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Summary analytics presented with RAWBLOCK's square-edged visual language.
class SummaryPage extends GetView<HomeController> {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.summary(context, controller: controller),
      body: Obx(() {
        if (controller.trxC.isLoading.value ||
            controller.categoryC.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        final month = controller.selectedMonth.value;
        final isBreakdown = controller.breakdownTab.value;
        final isMoneyOut = controller.moneyOutSelected.value;
        final income = controller.monthIncome(month);
        final expense = controller.monthExpense(month);
        final chartData = controller.breakdownChartData;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Month Navigator
                MonthNavigator(
                  month: month,
                  onPrevious: controller.goToPreviousMonth,
                  onNext: controller.goToNextMonth,
                ),
                const SizedBox(height: 10),

                // Money Card Info
                Row(
                  children: [
                    Expanded(
                      child: MoneyCard(
                        label: Dictionary.moneyOut,
                        amount: expense,
                        color: Theme.of(context).colorScheme.error,
                        isSelected: isMoneyOut,
                        onTap: () => controller.setMoneySide(true),
                        isIncome: false,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: MoneyCard(
                        label: Dictionary.moneyIn,
                        amount: income,
                        color: Theme.of(context).colorScheme.tertiary,
                        isSelected: !isMoneyOut,
                        onTap: () => controller.setMoneySide(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                /// Breakdown
                if (isBreakdown) ...[
                  // Chart
                  if (chartData.isNotEmpty)
                    _buildBreakdownChart(
                      context,
                      chartData: chartData,
                      isMoneyOut: isMoneyOut,
                    )
                  else
                    _EmptyPanel(message: Dictionary.noTransactions),
                  const SizedBox(height: 10),

                  // Budget Progress
                  if (isMoneyOut &&
                      controller.categoryC.overallMonthlyBudget.value > 0) ...[
                    _buildBudgetProgress(context, expense),
                    const SizedBox(height: 12),
                  ],

                  // Category List
                  if (chartData.isNotEmpty)
                    _buildCategoryList(context, chartData),
                ] else ...[
                  /// Trends
                  // Insight
                  _buildTrendInsight(context),
                  const SizedBox(height: 10),

                  // Chart
                  _buildTrendChart(context, month, isMoneyOut),
                  const SizedBox(height: 10),

                  // Category List
                  if (chartData.isNotEmpty)
                    _buildCategoryList(context, chartData),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  // Breakdown Chart
  Widget _buildBreakdownChart(
    BuildContext context, {
    required List<CategoryChartItem> chartData,
    required bool isMoneyOut,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isMoneyOut
                      ? Dictionary.expenseBreakdown.toUpperCase()
                      : Dictionary.incomeBreakdown.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              _OutlinedBadge(
                label: '${chartData.length} ${Dictionary.categoryItem}',
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 2, thickness: 3, color: Colors.black),
          ),
          PieChartDistribution(
            title: isMoneyOut ? Dictionary.moneyOut : Dictionary.moneyIn,
            dataItems: chartData,
            showTitle: false,
          ),
        ],
      ),
    );
  }

  // Budget Progress
  Widget _buildBudgetProgress(BuildContext context, double expense) {
    final budget = controller.categoryC.overallMonthlyBudget.value;
    final ratio = budget <= 0 ? 0.0 : expense / budget;
    final isOverBudget = ratio > 1;

    return InkWell(
      onTap: () => Get.toNamed(RouteNames.budgetSetting),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 3,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${Dictionary.budgetUsed.toUpperCase()}:',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        FormatHelper.currencyFormatter.format(expense),
                        style: AppTheme.monoTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isOverBudget
                              ? Theme.of(context).colorScheme.error
                              : Colors.black,
                        ),
                      ),
                      Text(
                        '/ ${FormatHelper.currencyFormatter.format(budget)} '
                        '(${(ratio * 100).round()}%)',
                        style: AppTheme.monoTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, size: 15),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              height: 20,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppTheme.surfaceSunken,
                border: Border.all(color: Colors.black, width: 3),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                  child: ColoredBox(
                    color: isOverBudget
                        ? Theme.of(context).colorScheme.error
                        : Colors.black,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Trend Insight
  Widget _buildTrendInsight(BuildContext context) {
    final isExpense = controller.moneyOutSelected.value;
    final isIncrease = controller.isComparisonIncrease;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: isIncrease != isExpense
                  ? Theme.of(context).colorScheme.tertiary
                  : Theme.of(context).colorScheme.error,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: Icon(
              isIncrease ? Icons.trending_up : Icons.trending_down,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),

          // Insight
          Expanded(
            child: Text(
              controller.comparisonInsightText.toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  // Trend Chart
  Widget _buildTrendChart(
    BuildContext context,
    DateTime month,
    bool isMoneyOut,
  ) {
    final months = controller.trendMonths;
    final firstMonth = DateFormat('MMM', 'en_EN').format(months.first.month);
    final lastMonth = DateFormat('MMM', 'en_EN').format(month);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Dictionary.monthTrends.toUpperCase(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              _OutlinedBadge(
                label:
                    '${firstMonth.toUpperCase()} - ${lastMonth.toUpperCase()}',
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 3, thickness: 3, color: Colors.black),
          ),
          MonthlyTrendChart(months: months, showExpense: isMoneyOut),
        ],
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    List<CategoryChartItem> chartData,
  ) {
    // Expenses Budget
    final limits = <String, double>{
      if (controller.moneyOutSelected.value)
        for (final category in controller.categoryC.expenseCategories)
          category.name: category.monthlyLimit ?? 0,
    };

    return CategoryTableCard(
      leftHeader: Dictionary.category,
      rightHeader: Dictionary.shareAmount,
      rows: chartData.asMap().entries.map((entry) {
        final item = entry.value;
        final isLast = entry.key == chartData.length - 1;
        final limit = limits[item.categoryName] ?? 0;
        final isOverBudget = limit > 0 && item.amount > limit;

        return CategoryTableRow(
          name: item.categoryName,
          description: isOverBudget
              ? 'Over budget = ${FormatHelper.currencyFormatter.format(item.amount - limit)}'
              : null,
          colorDesc: Theme.of(context).colorScheme.error,
          icon: item.icon,
          color: item.segmentColor,
          amount: item.amount,
          subtitle: '${item.percentage}%',
          showDivider: !isLast,
        );
      }).toList(),
    );
  }
}

class _OutlinedBadge extends StatelessWidget {
  final String label;

  const _OutlinedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSunken,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Text(
        label,
        style: AppTheme.monoTextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final String message;

  const _EmptyPanel({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}
