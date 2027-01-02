import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:material_ui/material_ui.dart';

class WalletCard extends StatelessWidget {
  final Wallet wallet;
  final VoidCallback onTap;

  const WalletCard({super.key, required this.wallet, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSavings = wallet.type == 'savings';
    final posLimit = wallet.pos ?? 0.0;
    final hasLimit = posLimit > 0;
    final isNegative = wallet.balance < 0;
    final isOverlimit = isNegative || (hasLimit && wallet.balance > posLimit);

    final Color accentColor = isOverlimit
        ? Theme.of(context).colorScheme.error
        : CategoryHelper.hexToColor(wallet.color);

    final double ratio;
    if (isNegative) {
      ratio = 1.0;
    } else if (hasLimit) {
      ratio = (wallet.balance / posLimit).clamp(0.0, 1.0);
    } else {
      ratio = 0.0;
    }

    final String progressLabel;
    final String percentageText;
    
    if (isOverlimit) {
      progressLabel = Dictionary.overLimit;
      percentageText = hasLimit
          ? '${((wallet.balance.abs() / posLimit) * 100).toStringAsFixed(1)}%'
          : '100%';
    } else {
      progressLabel = isSavings
          ? Dictionary.goalProgress
          : Dictionary.limitUsage;
      percentageText = hasLimit
          ? '${(ratio * 100).toStringAsFixed(1)}%'
          : '0.0%';
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    wallet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 8),

            // Nominal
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
                  TextSpan(
                    text: FormatHelper.currencyFormatter.format(wallet.balance),
                  ),
                  TextSpan(
                    text:
                        ' / ${FormatHelper.currencyFormatter.format(posLimit)}',
                    style: AppTheme.monoTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Progress Bar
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
                  widthFactor: ratio,
                  child: ColoredBox(
                    color: accentColor,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  progressLabel,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: isOverlimit
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isOverlimit
                        ? Theme.of(context).colorScheme.error
                        : Colors.black54,
                  ),
                ),
                Text(
                  percentageText,
                  style: AppTheme.monoTextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isOverlimit
                        ? Theme.of(context).colorScheme.error
                        : Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
