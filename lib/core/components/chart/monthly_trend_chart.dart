import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class MonthlyTrendChart extends StatelessWidget {
  final List<MonthlyTotal> months;
  final bool showExpense;

  const MonthlyTrendChart({
    super.key,
    required this.months,
    required this.showExpense,
  });

  @override
  Widget build(BuildContext context) {
    final values = months
        .map((m) => showExpense ? m.expense : m.income)
        .toList();
    final maxVal = values.isEmpty
        ? 1.0
        : values.reduce((a, b) => a > b ? a : b);
    final chartMax = maxVal == 0 ? 1.0 : maxVal * 1.1;

    return SizedBox(
      height: 225,
      child: BarChart(
        BarChartData(
          maxY: chartMax,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(
            mouseCursorResolver: (event, response) => response?.spot != null
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.white,
              tooltipBorder: const BorderSide(color: Colors.black, width: 2),
              tooltipBorderRadius: BorderRadius.zero,
              tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              tooltipMargin: 8,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${DateFormat('MMM yyyy').format(months[groupIndex].month).toUpperCase()}\n',
                  Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: FormatHelper.currencyFormatter.format(rod.toY),
                      style: AppTheme.monoTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: showExpense
                            ? Theme.of(context).colorScheme.error
                            : Colors.black,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.black26, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    _compactNumber(value),
                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= months.length) {
                    return const SizedBox.shrink();
                  }
                  final isSelected = index == months.length - 1;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      DateFormat(
                        'MMM yyyy',
                      ).format(months[index].month).toUpperCase(),
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? (showExpense
                                  ? Theme.of(context).colorScheme.error
                                  : Colors.black)
                            : Colors.black87,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(months.length, (index) {
            final value = showExpense
                ? months[index].expense
                : months[index].income;
            final isSelected = index == months.length - 1;

            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: value,
                  width: 32,
                  borderRadius: BorderRadius.circular(0),
                  color: isSelected
                      ? (showExpense
                            ? Theme.of(context).colorScheme.error
                            : Colors.black)
                      : (showExpense
                            ? Theme.of(
                                context,
                              ).colorScheme.error.withValues(alpha: 0.4)
                            : Colors.black26),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  String _compactNumber(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)} m';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)} k';
    return value.toStringAsFixed(0);
  }
}
