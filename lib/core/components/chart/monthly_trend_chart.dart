import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class MonthlyTrendChart extends StatelessWidget {
  final List<MonthlyTotal> months;
  final bool showExpense; // true = pakai nilai expense, false = income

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
    final chartMax = maxVal == 0 ? 1.0 : maxVal * 1.3;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          maxY: chartMax,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: chartMax / 4,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: Colors.grey.shade200, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Text(
                    _compactNumber(value),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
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
                      DateFormat('MMM').format(months[index].month),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? (showExpense
                                  ? Theme.of(context).colorScheme.error
                                  : Colors.black)
                            : Colors.grey,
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
                  borderRadius: BorderRadius.circular(1),
                  color: isSelected
                      ? (showExpense
                            ? Theme.of(context).colorScheme.error
                            : Colors.black)
                      : (showExpense
                            ? Theme.of(
                                context,
                              ).colorScheme.error.withValues(alpha: 0.35)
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
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}m';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}k';
    return value.toStringAsFixed(0);
  }
}
