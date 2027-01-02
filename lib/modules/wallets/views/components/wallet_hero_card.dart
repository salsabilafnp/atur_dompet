import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/square_button.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class WalletHeroCard extends StatelessWidget {
  final Wallet wallet;
  final VoidCallback onEdit;

  const WalletHeroCard({super.key, required this.wallet, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final double limit = wallet.pos ?? 0.0;
    final bool hasLimit = limit > 0;
    final bool isNegative = wallet.balance < 0;
    final double ratio = isNegative
        ? 1.0
        : (hasLimit ? (wallet.balance / limit) : 0.0);
    final bool isOverLimit = isNegative || (hasLimit && wallet.balance > limit);
    final String percentage = isOverLimit
        ? '100%'
        : (hasLimit ? '${(ratio * 100).toStringAsFixed(1)}%' : '0.0%');
    final Color barColor = isOverLimit
        ? Theme.of(context).colorScheme.error
        : CategoryHelper.hexToColor(wallet.color);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon, Type Badge, EditBtn
          Row(
            children: [
              // Wallet icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CategoryHelper.hexToColor(wallet.color),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onPrimary,
                    width: 2,
                  ),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              // Wallet type label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.type == 'main'
                          ? Dictionary.main.toUpperCase()
                          : Dictionary.savings.toUpperCase(),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      wallet.name,
                      style: Theme.of(context).textTheme.headlineMedium!
                          .copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                    ),
                  ],
                ),
              ),

              // Edit Button
              SquareButton(
                onClick: onEdit,
                icon: Icons.edit,
                tooltip: Dictionary.editBtn,
                colorBtn: Theme.of(context).colorScheme.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Balance
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: AppTheme.monoTextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: isOverLimit
                    ? Theme.of(context).colorScheme.error
                    : Colors.white,
              ),
              children: [
                TextSpan(
                  text: FormatHelper.currencyFormatter.format(wallet.balance),
                ),
                TextSpan(
                  text: hasLimit
                      ? ' / ${FormatHelper.currencyFormatter.format(limit)}'
                      : '',
                  style: AppTheme.monoTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          // Sharp Progress Bar
          if (hasLimit) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                        child: Container(
                          decoration: BoxDecoration(
                            color: barColor,
                            border: ratio > 0 && ratio < 1
                                ? const Border(
                                    right: BorderSide(
                                      color: Colors.black,
                                      width: 3,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$percentage%',
                  style: AppTheme.monoTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isOverLimit ? AppTheme.error : Colors.white,
                  ),
                ),
              ],
            ),
          ],

          // Transfer / Top Up Button
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                final isSavings = wallet.type == 'savings';
                Get.toNamed(
                  RouteNames.addTransaction,
                  arguments: {
                    'type': TransactionType.transfer,
                    if (isSavings)
                      'destinationWalletId': wallet.id
                    else
                      'walletId': wallet.id,
                  },
                );
              },
              icon: Icon(
                wallet.type == 'savings' ? Icons.add : Icons.swap_horiz,
                size: 18,
              ),
              label: Text(
                wallet.type == 'savings'
                    ? Dictionary.topUp.toUpperCase()
                    : Dictionary.transfer.toUpperCase(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
