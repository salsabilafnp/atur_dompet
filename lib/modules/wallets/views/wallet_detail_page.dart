import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Detail 1 dompet: ringkasan saldo + daftar transaksi yang memakai dompet
/// ini saja (baik sebagai sumber dana maupun tujuan transfer).
class WalletDetailPage extends StatelessWidget {
  final Wallet wallet;

  const WalletDetailPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final trxC = Get.find<TransactionController>();
    final walletC = Get.find<WalletController>();

    return Scaffold(
      appBar: CustomAppBar.standard(title: wallet.name),
      body: Obx(() {
        // Ambil data wallet terbaru (saldo bisa berubah setelah transaksi)
        final allWallets = [...walletC.mainWallets, ...walletC.savingsWallets];
        final currentWallet = allWallets.firstWhere(
          (w) => w.id == wallet.id,
          orElse: () => wallet,
        );

        // Transaksi yang memakai dompet ini: sebagai sumber ATAU tujuan transfer
        final walletTransactions =
            trxC.allTransactions
                .where(
                  (t) =>
                      t.walletId == wallet.id ||
                      t.destinationWalletId == wallet.id,
                )
                .toList()
              ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

        final groups = _groupByDate(walletTransactions);

        return RefreshIndicator(
          color: Colors.black,
          onRefresh: trxC.fetchTransactions,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(15),
            children: [
              // Summary card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: CategoryHelper.hexToColor(currentWallet.color),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentWallet.type == 'main'
                                ? Dictionary.main.toUpperCase()
                                : Dictionary.savings.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            FormatHelper.currencyFormatter.format(
                              currentWallet.balance,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if ((currentWallet.pos ?? 0) > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Limit: ${FormatHelper.currencyFormatter.format(currentWallet.pos ?? 0)}',
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text(
                Dictionary.transactions.toUpperCase(),
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 10),

              if (trxC.isLoading.value && walletTransactions.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  ),
                )
              else if (groups.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: Text(Dictionary.noTransaction)),
                )
              else
                ...groups.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.black, width: 3),
                            ),
                          ),
                          padding: const EdgeInsets.only(bottom: 5),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            entry.key,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Column(
                            children: entry.value
                                .map((trx) => _buildTransactionItem(trx))
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      }),
    );
  }

  Map<String, List<Transaction>> _groupByDate(List<Transaction> transactions) {
    final Map<String, List<Transaction>> groups = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var trx in transactions) {
      final date = trx.transactionDate;
      final trxDay = DateTime(date.year, date.month, date.day);

      String groupKey;
      if (trxDay == today) {
        groupKey = 'HARI INI';
      } else if (trxDay == yesterday) {
        groupKey = 'KEMARIN';
      } else {
        groupKey = DateFormat('dd MMM yyyy').format(date).toUpperCase();
      }

      groups.putIfAbsent(groupKey, () => []).add(trx);
    }

    return groups;
  }

  // Transaction Item (dalam konteks dompet ini). Transfer ditandai arah
  // masuk/keluar relatif terhadap dompet yang sedang dilihat.
  Widget _buildTransactionItem(Transaction trx) {
    final isOutgoing = trx.walletId == wallet.id;
    final isTransfer = trx.type == TransactionType.transfer;

    bool isExpenseLike;
    String subtitle;

    if (isTransfer) {
      isExpenseLike = isOutgoing; // keluar dari dompet ini = merah
      subtitle = isOutgoing ? 'Transfer Keluar' : 'Transfer Masuk';
    } else {
      isExpenseLike = trx.type == TransactionType.expense;
      subtitle =
          "${trx.type.toUpperCase()}${trx.categoryName != null && trx.categoryName!.isNotEmpty ? " - ${trx.categoryName!.toUpperCase()}" : ""}";
    }

    final amountColor = isExpenseLike ? AppTheme.error : AppTheme.success;
    final amountPrefix = isExpenseLike ? '- ' : '+ ';
    final title = (trx.title.isNotEmpty)
        ? trx.title.toUpperCase()
        : trx.type.toUpperCase();

    return InkWell(
      onTap: () => Get.toNamed(RouteNames.editTransaction, arguments: trx),
      onLongPress: () => Get.toNamed(
        RouteNames.transactionLogs,
        arguments: {'transactionId': trx.id, 'title': 'Riwayat: ${trx.title}'},
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.black, width: 2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: isTransfer
                    ? Colors.blueGrey
                    : CategoryHelper.hexToColor(trx.categoryColor),
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: Icon(
                isTransfer
                    ? (isOutgoing ? Icons.call_made : Icons.call_received)
                    : CategoryHelper.getIconData(trx.categoryIcon),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              '$amountPrefix${FormatHelper.currencyFormatter.format(trx.amount)}',
              style: TextStyle(
                color: amountColor,
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
