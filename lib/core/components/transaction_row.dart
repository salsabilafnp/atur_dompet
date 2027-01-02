import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class TransactionRow extends StatelessWidget {
  final Transaction trx;
  final String? contextWalletId;

  const TransactionRow({super.key, required this.trx, this.contextWalletId});

  @override
  Widget build(BuildContext context) {
    final trxC = Get.find<TransactionController>();
    final isTransfer = trx.type == TransactionType.transfer;
    final hasWalletContext = contextWalletId != null;
    final isOutgoing = hasWalletContext && trx.walletId == contextWalletId;

    final bool isExpenseLike;
    final String subtitle;
    final Color iconBgColor;
    final IconData iconData;

    final categoryLabel =
        (trx.categoryName != null && trx.categoryName!.isNotEmpty)
        ? trx.categoryName!.toUpperCase()
        : '';

    if (hasWalletContext && isTransfer) {
      // Mark: TF in/out from Wallet
      isExpenseLike = isOutgoing;
      subtitle = isOutgoing ? Dictionary.tfOut : Dictionary.tfIn;
      iconBgColor = Colors.blueGrey;
      iconData = isOutgoing ? Icons.call_made : Icons.call_received;
    } else {
      // Non-TF - Trx Page
      isExpenseLike = trx.type == TransactionType.expense || isTransfer;
      final sourceWalletName = trxC.getWalletName(trx.walletId);
      final destWalletName = trxC.getWalletName(trx.destinationWalletId);

      final walletLabel = (isTransfer && destWalletName.isNotEmpty)
          ? '$sourceWalletName → $destWalletName'
          : sourceWalletName;

      subtitle = [
        if (categoryLabel.isNotEmpty) categoryLabel,
        if (walletLabel.isNotEmpty) walletLabel,
      ].join(' - ');

      iconBgColor = CategoryHelper.hexToColor(trx.categoryColor);
      iconData = CategoryHelper.getIconData(trx.categoryIcon);
    }

    final amountColor = isExpenseLike
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.tertiary;
    final amountPrefix = isExpenseLike ? '- ' : '+ ';
    final title = (trx.title.isNotEmpty) ? trx.title : trx.type;

    return InkWell(
      onTap: () => Get.toNamed(RouteNames.editTransaction, arguments: trx),
      onLongPress: () => Get.toNamed(
        RouteNames.transactionLogs,
        arguments: {'transactionId': trx.id, 'title': 'Riwayat: ${trx.title}'},
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black, width: 2)),
        ),
        child: Row(
          children: [
            // Icon Box
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: iconBgColor,
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Icon(iconData, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 12),

            // Texts (Title & Subtitle)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: Theme.of(context).textTheme.headlineSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle.toUpperCase(),
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Amount
            Text(
              '$amountPrefix${FormatHelper.currencyFormatter.format(trx.amount)}',
              style: AppTheme.monoTextStyle(
                color: amountColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
