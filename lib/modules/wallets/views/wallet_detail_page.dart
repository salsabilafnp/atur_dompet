import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/transaction_row.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_form_sheet.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_hero_card.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class WalletDetailPage extends StatelessWidget {
  final Wallet wallet;

  const WalletDetailPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final trxC = Get.find<TransactionController>();
    final walletC = Get.find<WalletController>();

    return Scaffold(
      appBar: CustomAppBar.standard(
        title: wallet.name,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: Dictionary.deleteBtn,
            onPressed: () => WalletFormSheet.confirmDelete(
              controller: walletC,
              wallet: wallet,
              onAfterDelete: () => Get.back(),
            ),
          ),
        ],
      ),
      body: Obx(() {
        // Wallet Source Trx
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
            padding: const EdgeInsets.all(12),
            children: [
              // Summary card
              WalletHeroCard(
                wallet: wallet,
                onEdit: () => WalletFormSheet.show(
                  context,
                  controller: walletC,
                  wallet: wallet,
                ),
              ),
              const SizedBox(height: 16),

              // Transactions list
              Text(
                Dictionary.transactions.toUpperCase(),
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 10),

              if (trxC.isLoading.value && walletTransactions.isEmpty)
                // Loading indicator
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  ),
                )
              else if (groups.isEmpty)
                // No transactions
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(child: Text(Dictionary.noTransaction)),
                )
              else
                // List of grouped transactions
                ...groups.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date header
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: Colors.black, width: 3),
                            ),
                          ),
                          padding: const EdgeInsets.only(bottom: 5),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            entry.key,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),

                        // Transactions list
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = 8.0;
                            final columns = constraints.maxWidth >= 720 ? 2 : 1;
                            final width =
                                (constraints.maxWidth -
                                    spacing * (columns - 1)) /
                                columns;

                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: [
                                for (final trx in entry.value)
                                  SizedBox(
                                    width: width,
                                    child: TransactionRow(
                                      trx: trx,
                                      contextWalletId: wallet.id,
                                    ),
                                  ),
                              ],
                            );
                          },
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
}
