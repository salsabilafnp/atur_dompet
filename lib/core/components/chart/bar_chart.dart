// Graphic Chart
import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:material_ui/material_ui.dart';

class BarChartDistribution extends StatelessWidget {
  final String title;
  final String totalAmount;
  final String? amountPercentage;
  final List<CategoryChartItem> dataItems;

  const BarChartDistribution({
    super.key,
    required this.title,
    required this.totalAmount,
    this.amountPercentage,
    required this.dataItems,
  });

  @override
  Widget build(BuildContext context) {
    if (dataItems.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title.toUpperCase(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '$totalAmount${amountPercentage == null ? '' : ' ($amountPercentage%)'}',
              style: AppTheme.monoTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.end,
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Graphic Bar Stacked
        Container(
          height: 50,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 2),
          ),
          child: Row(
            children: dataItems.map((item) {
              return Expanded(
                flex: item.percentage,
                child: GestureDetector(
                  onTap: () => showChartDetailSheet(item),
                  child: Container(
                    decoration: BoxDecoration(
                      color: item.segmentColor,
                      // Divider
                      border: Border(
                        right: dataItems.indexOf(item) != dataItems.length - 1
                            ? const BorderSide(color: Colors.black, width: 1)
                            : BorderSide.none,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${item.percentage}%',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall!.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),

        // Legend
        Wrap(
          spacing: 10,
          runSpacing: 5,
          children: dataItems.map((item) {
            return InkWell(
              onTap: () => showChartDetailSheet(item),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Color Box
                  Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: item.segmentColor,
                      border: Border.all(color: Colors.black, width: 1),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Category Name
                  Text(
                    item.categoryName.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
