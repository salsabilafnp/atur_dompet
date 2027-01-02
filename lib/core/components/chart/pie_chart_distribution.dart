import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class PieChartDistribution extends StatelessWidget {
  final String title;
  final List<CategoryChartItem> dataItems;
  final bool showTitle;

  const PieChartDistribution({
    super.key,
    required this.title,
    required this.dataItems,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    if (dataItems.isEmpty) return const SizedBox.shrink();

    final total = dataItems.fold<double>(0, (sum, item) => sum + item.amount);
    final centerLabel = title.toUpperCase().replaceFirst('MONEY ', 'TOTAL ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          Text(
            title.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 225,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 50,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, pieTouchResponse) {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        return;
                      }

                      final touchedIndex =
                          pieTouchResponse.touchedSection!.touchedSectionIndex;
                      if (touchedIndex >= 0 && event is FlTapDownEvent) {
                        if (Get.isBottomSheetOpen == true) return;
                        showChartDetailSheet(dataItems[touchedIndex]);
                      }
                    },
                  ),
                  sections: dataItems.map((data) {
                    return PieChartSectionData(
                      color: data.segmentColor,
                      value: data.percentage.toDouble(),
                      title: '${data.percentage}%',
                      radius: 60,
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
              IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          FormatHelper.currencyFormatter.format(total),
                          style: AppTheme.monoTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
