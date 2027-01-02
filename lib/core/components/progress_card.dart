import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:material_ui/material_ui.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final Color titleColor;
  final Color barColor;
  final Widget? leading;
  final Widget? trailing;
  final double amount;

  /// null = without progress bar
  final double? limit;
  final String progressLabel;

  /// Progress when [limit] null
  final String? note;

  /// Warning Ratio
  final double? warningAt;
  final VoidCallback? onTap;

  const ProgressCard({
    super.key,
    required this.title,
    required this.amount,
    this.limit,
    this.titleColor = Colors.black,
    this.barColor = Colors.black,
    this.progressLabel = Dictionary.limitUsage,
    this.leading,
    this.trailing,
    this.note,
    this.warningAt,
    this.onTap,
  });

  factory ProgressCard.wallet({
    Key? key,
    required Wallet wallet,
    required VoidCallback onTap,
  }) {
    final color = CategoryHelper.hexToColor(wallet.color);

    return ProgressCard(
      key: key,
      title: wallet.name,
      titleColor: color,
      barColor: color,
      amount: wallet.balance,
      limit: wallet.pos ?? 0,
      progressLabel: wallet.type == 'savings'
          ? Dictionary.goalProgress
          : Dictionary.limitUsage,
      trailing: const _DetailBadge(),
      onTap: onTap,
    );
  }

  factory ProgressCard.category({
    Key? key,
    required CategoryTransaction category,
    required double spent,
    required bool isExpense,
    Widget? trailing,
  }) {
    return ProgressCard(
      key: key,
      title: category.name.toUpperCase(),
      amount: spent,
      limit: isExpense && category.hasLimit ? category.monthlyLimit : null,
      note: isExpense
          ? 'Spent ${FormatHelper.currencyFormatter.format(spent)} · No limit'
          : null,
      warningAt: 0.85,
      leading: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: CategoryHelper.hexToColor(category.color),
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Icon(
          CategoryHelper.getIconData(category.icon),
          color: Colors.white,
          size: 20,
        ),
      ),
      trailing: trailing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = limit ?? 0;
    final isNegative = amount < 0;
    final isOver = isNegative || (max > 0 && amount > max);
    final ratio = max > 0 ? amount.abs() / max : (isNegative ? 1.0 : 0.0);
    final isAlert = isOver || (warningAt != null && ratio >= warningAt!);
    final error = theme.colorScheme.error;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: isOver ? error : titleColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),

            if (limit == null) ...[
              if (note != null) ...[
                const SizedBox(height: 8),
                Text(
                  note!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.black54,
                  ),
                ),
              ],
            ] else ...[
              const SizedBox(height: 8),

              // Nominal
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    text: FormatHelper.currencyFormatter.format(amount),
                    style: AppTheme.monoTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isOver ? error : Colors.black,
                    ),
                    children: [
                      TextSpan(
                        text:
                            ' / ${FormatHelper.currencyFormatter.format(max)}',
                        style: AppTheme.monoTextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Progress bar
              Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSunken,
                  border: Border.all(color: Colors.black, width: 2),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: isNegative
                        ? 1.0
                        : ratio.clamp(0.0, 1.0).toDouble(),
                    child: ColoredBox(
                      color: isAlert ? error : barColor,
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Label & persentase
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isOver ? Dictionary.overLimit : progressLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: isOver ? FontWeight.bold : FontWeight.normal,
                      color: isAlert ? error : Colors.black54,
                    ),
                  ),
                  Text(
                    '${(ratio * 100).toStringAsFixed(1)}%',
                    style: AppTheme.monoTextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isAlert ? error : Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailBadge extends StatelessWidget {
  const _DetailBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(Dictionary.detailBtn),
          SizedBox(width: 4),
          Icon(Icons.arrow_forward, size: 16),
        ],
      ),
    );
  }
}
