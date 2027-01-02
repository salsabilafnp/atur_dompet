import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:material_ui/material_ui.dart';

class WalletSummaryCard extends StatelessWidget {
  final String label;
  final String description;
  final double totalBalance;
  final int activeCount;
  final VoidCallback onBtnTap;
  final String? actionLabel;
  final IconData? actionIcon;

  const WalletSummaryCard({
    super.key,
    required this.label,
    required this.description,
    required this.totalBalance,
    required this.activeCount,
    required this.onBtnTap,
    this.actionLabel,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 5),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 600;

          final infoSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Label and Active Count
                  Container(
                    padding: const EdgeInsets.all(6),
                    color: Colors.black,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Text(
                      '$activeCount Active',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),

              // Total Balance
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  FormatHelper.currencyFormatter.format(totalBalance),
                  style: AppTheme.monoTextStyle(
                    fontSize: isTablet ? 42 : 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                description.toUpperCase(),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: Colors.black54),
              ),
            ],
          );

          // Transfer/Top Up Button
          final actionBtn = OutlinedButton.icon(
            onPressed: onBtnTap,
            icon: Icon(actionIcon ?? Icons.swap_horiz, size: 18),
            label: Text((actionLabel ?? Dictionary.transfer).toUpperCase()),
          );

          if (isTablet) {
            return Row(
              children: [
                Expanded(child: infoSection),
                const SizedBox(width: 12),
                actionBtn,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [infoSection, const SizedBox(height: 12), actionBtn],
          );
        },
      ),
    );
  }
}
