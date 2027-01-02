import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:material_ui/material_ui.dart';

/// Category Table Card
class CategoryTableCard extends StatelessWidget {
  final String leftHeader;
  final String rightHeader;
  final List<Widget> rows;
  final Widget? emptyWidget;

  const CategoryTableCard({
    super.key,
    required this.leftHeader,
    required this.rightHeader,
    required this.rows,
    this.emptyWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 3),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            color: AppTheme.surfaceSunken,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    leftHeader.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  rightHeader.toUpperCase(),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 2, thickness: 3, color: Colors.black),
          if (rows.isEmpty && emptyWidget != null) emptyWidget! else ...rows,
        ],
      ),
    );
  }
}

/// Category Table Row
class CategoryTableRow extends StatelessWidget {
  final String name;
  final String? description;
  final Color? colorDesc;
  final String? icon;
  final Color color;
  final double amount;
  final String? subtitle;
  final bool showDivider;
  final VoidCallback? onTap;
  final bool showArrow;

  const CategoryTableRow({
    super.key,
    required this.name,
    this.description,
    this.colorDesc,
    required this.icon,
    required this.color,
    required this.amount,
    this.subtitle,
    this.showDivider = false,
    this.onTap,
    this.showArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: Colors.black, width: 2))
            : null,
      ),
      child: Row(
        children: [
          // Icon Box
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: Icon(
              CategoryHelper.getIconData(icon),
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (description != null)
                  Text(
                    description!,
                    style: AppTheme.monoTextStyle(
                      fontSize: 10,
                      color: colorDesc!,
                    ),
                  ),
              ],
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
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppTheme.monoTextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54,
                  ),
                ),
            ],
          ),
          if (showArrow) ...[
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward, size: 16),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(onTap: onTap, child: content);
  }
}
