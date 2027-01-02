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
import 'package:atur_dompet/modules/dashboard/views/components/month_navigator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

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
                      child: _MoneyCard(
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
                      child: _MoneyCard(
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
                // Breakdown
                if (isBreakdown) ...[
                  if (chartData.isNotEmpty)
                    _buildBreakdownChart(
                      context,
                      chartData: chartData,
                      isMoneyOut: isMoneyOut,
                    )
                  else
                    _EmptyPanel(message: Dictionary.noCategory),
                  const SizedBox(height: 10),
                  if (isMoneyOut &&
                      controller.categoryC.overallMonthlyBudget.value > 0) ...[
                    _buildBudgetProgress(context, expense),
                    const SizedBox(height: 12),
                  ],
                  if (chartData.isNotEmpty)
                    _buildCategoryList(context, chartData),
                ] else ...[
                  _buildTrendInsight(context),
                  const SizedBox(height: 10),
                  _buildTrendChart(context, month, isMoneyOut),
                  const SizedBox(height: 10),
                  if (chartData.isNotEmpty)
                    _buildCategoryList(context, chartData)
                  else
                    _EmptyPanel(message: Dictionary.noCategory),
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
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isExpense
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.tertiary,
              border: Border.all(color: Colors.black, width: 3),
            ),
            child: Icon(
              isExpense ? Icons.trending_down : Icons.trending_up,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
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
    return CategoryTableCard(
      leftHeader: Dictionary.category,
      rightHeader: Dictionary.shareAmount,
      rows: chartData.asMap().entries.map((entry) {
        final item = entry.value;
        final isLast = entry.key == chartData.length - 1;
        return CategoryTableRow(
          name: item.categoryName,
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

// WIDGET MONEY CARD
class _MoneyCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isIncome;

  const _MoneyCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.isSelected,
    required this.onTap,
    this.isIncome = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: isSelected ? 5 : 3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Icon(
                    isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                    color: color,
                    size: 15,
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  FormatHelper.currencyFormatter.format(amount),
                  style: AppTheme.monoTextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlinedBadge extends StatelessWidget {
  final String label;

  const _OutlinedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSunken,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTheme.monoTextStyle(fontSize: 9, fontWeight: FontWeight.bold),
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
