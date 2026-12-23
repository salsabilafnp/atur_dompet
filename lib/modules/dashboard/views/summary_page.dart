import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/monthly_trend_chart.dart';
import 'package:atur_dompet/core/components/pie_chart.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:atur_dompet/modules/dashboard/views/report_export_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Summary analytics presented with RAWBLOCK's square-edged visual language.
class SummaryPage extends GetView<HomeController> {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        toolbarHeight: 72,
        leadingWidth: 52,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10, top: 14, bottom: 14),
          child: _SquareIconButton(
            icon: Icons.settings_outlined,
            tooltip: Dictionary.budgetSetting,
            onPressed: () => Get.toNamed(RouteNames.budgetSetting),
          ),
        ),
        titleSpacing: 8,
        title: Obx(
          () => Container(
            height: 42,
            constraints: const BoxConstraints(maxWidth: 260),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black, width: 3),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryTab(
                    label: Dictionary.breakdown,
                    selected: controller.breakdownTab.value,
                    showDivider: true,
                    onTap: () => controller.setBreakdownTab(true),
                  ),
                ),
                Expanded(
                  child: _SummaryTab(
                    label: Dictionary.trends,
                    selected: !controller.breakdownTab.value,
                    onTap: () => controller.setBreakdownTab(false),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10, top: 14, bottom: 14),
            child: _ExportButton(onPressed: () => _showExportDialog(context)),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(3),
          child: ColoredBox(color: Colors.black, child: SizedBox(height: 3)),
        ),
      ),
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
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _MonthNavigator(
                  month: month,
                  onPrevious: controller.goToPreviousMonth,
                  onNext: controller.goToNextMonth,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MoneyCard(
                        label: Dictionary.moneyOut,
                        amount: expense,
                        color: AppTheme.error,
                        isSelected: isMoneyOut,
                        onTap: () => controller.setMoneySide(true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _MoneyCard(
                        label: Dictionary.moneyIn,
                        amount: income,
                        color: AppTheme.success,
                        isSelected: !isMoneyOut,
                        onTap: () => controller.setMoneySide(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (isBreakdown) ...[
                  if (chartData.isNotEmpty)
                    _buildBreakdownChart(
                      context,
                      chartData: chartData,
                      isMoneyOut: isMoneyOut,
                    )
                  else
                    _EmptyPanel(message: Dictionary.noCategory),
                  const SizedBox(height: 12),
                  if (isMoneyOut &&
                      controller.categoryC.overallMonthlyBudget.value > 0) ...[
                    _buildBudgetProgress(context, expense),
                    const SizedBox(height: 12),
                  ],
                  if (chartData.isNotEmpty)
                    _buildCategoryList(context, chartData),
                ] else ...[
                  _buildTrendInsight(context),
                  const SizedBox(height: 12),
                  _buildTrendChart(context, month, isMoneyOut),
                  const SizedBox(height: 12),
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

  void _showExportDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ReportExportDialog(
        transactions: controller.trxC.allTransactions.toList(),
        savingsWalletIds: controller.walletC.savingsWallets
            .map((wallet) => wallet.id)
            .toSet(),
      ),
    );
  }

  Widget _buildBreakdownChart(
    BuildContext context, {
    required List<CategoryChartItem> chartData,
    required bool isMoneyOut,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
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
                  isMoneyOut ? 'EXPENSE BREAKDOWN' : 'INCOME BREAKDOWN',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              _OutlinedBadge(label: '${chartData.length} CATEGORIES'),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 3, thickness: 3, color: Colors.black),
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

  Widget _buildBudgetProgress(BuildContext context, double expense) {
    final budget = controller.categoryC.overallMonthlyBudget.value;
    final ratio = budget <= 0 ? 0.0 : expense / budget;
    final isOverBudget = ratio > 1;

    return InkWell(
      onTap: () => Get.toNamed(RouteNames.budgetSetting),
      child: Container(
        padding: const EdgeInsets.all(12),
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
                    spacing: 4,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${Dictionary.budgetUsed.toUpperCase()}:',
                        style: AppTheme.monoTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        FormatHelper.currencyFormatter.format(expense),
                        style: AppTheme.monoTextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isOverBudget ? AppTheme.error : Colors.black,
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
                const Icon(Icons.arrow_forward, size: 18),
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
                    color: isOverBudget ? AppTheme.error : Colors.black,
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

  Widget _buildTrendInsight(BuildContext context) {
    final isExpense = controller.moneyOutSelected.value;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isExpense ? AppTheme.error : AppTheme.success,
              border: Border.all(color: Colors.black, width: 3),
            ),
            child: Icon(
              isExpense ? Icons.trending_down : Icons.trending_up,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              controller.comparisonInsightText.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w900,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChart(
    BuildContext context,
    DateTime month,
    bool isMoneyOut,
  ) {
    final months = controller.trendMonths;
    final firstMonth = DateFormat('MMM', 'id_ID').format(months.first.month);
    final lastMonth = DateFormat('MMM', 'id_ID').format(month);

    return Container(
      padding: const EdgeInsets.all(16),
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
                  '3-MONTH TREND',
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: AppTheme.surfaceSunken,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'CATEGORY',
                    style: AppTheme.monoTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'SHARE / AMOUNT',
                  style: AppTheme.monoTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 3, thickness: 3, color: Colors.black),
          ...chartData.asMap().entries.map((entry) {
            final item = entry.value;
            final isLast = entry.key == chartData.length - 1;
            return _CategorySummaryRow(
              name: item.categoryName,
              amount: item.amount,
              percentage: item.percentage,
              color: item.segmentColor,
              showDivider: !isLast,
            );
          }),
        ],
      ),
    );
  }
}

class _SummaryTab extends StatelessWidget {
  final String label;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  const _SummaryTab({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.black : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: showDivider
                ? const Border(right: BorderSide(color: Colors.black, width: 3))
                : null,
          ),
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.monoTextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthNavigator extends StatelessWidget {
  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _MonthNavigator({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Row(
        children: [
          _SquareIconButton(
            icon: Icons.chevron_left,
            tooltip: 'Previous month',
            onPressed: onPrevious,
            borderWidth: 2,
            size: 36,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    DateFormat('MMM yyyy', 'id_ID').format(month).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
          ),
          _SquareIconButton(
            icon: Icons.chevron_right,
            tooltip: 'Next month',
            onPressed: onNext,
            borderWidth: 2,
            size: 36,
          ),
        ],
      ),
    );
  }
}

class _MoneyCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoneyCard({
    required this.label,
    required this.amount,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.all(12),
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
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.monoTextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  Container(width: 10, height: 10, color: color),
                ],
              ),
              const SizedBox(height: 6),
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

class _CategorySummaryRow extends StatelessWidget {
  final String name;
  final double amount;
  final int percentage;
  final Color color;
  final bool showDivider;

  const _CategorySummaryRow({
    required this.name,
    required this.amount,
    required this.percentage,
    required this.color,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Colors.black, width: 3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: Icon(Icons.circle, size: 13, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                FormatHelper.currencyFormatter.format(amount),
                textAlign: TextAlign.end,
                style: AppTheme.monoTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$percentage%',
                style: AppTheme.monoTextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ],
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

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final double borderWidth;
  final double size;

  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.borderWidth = 3,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: size,
        height: size,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: Colors.black,
            side: BorderSide(color: Colors.black, width: borderWidth),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: Icon(icon, size: 21),
        ),
      ),
    );
  }
}

class _ExportButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ExportButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: Colors.black,
        side: const BorderSide(color: Colors.black, width: 3),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
      label: Text(
        'PDF',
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
