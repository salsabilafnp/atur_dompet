import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/scroll_to_top.dart';
import 'package:atur_dompet/core/components/transaction_group.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_form_sheet.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_hero_card.dart';
import 'package:get/get.dart';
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

        final groups = trxC.groupByDate(walletTransactions);
        final dateKeys = groups.keys.toList();

        return ScrollToTop(
          builder: (scrollController) => RefreshIndicator(
            color: Colors.black,
            onRefresh: trxC.fetchTransactions,
            child: ListView.builder(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              // 1 item header + grup (atau 1 item loading/kosong)
              itemCount: 1 + (dateKeys.isEmpty ? 1 : dateKeys.length),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WalletHeroCard(
                        wallet: wallet,
                        onEdit: () => WalletFormSheet.show(
                          context,
                          controller: walletC,
                          wallet: wallet,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        Dictionary.transactions.toUpperCase(),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 10),
                    ],
                  );
                }

                if (dateKeys.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: trxC.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(Dictionary.noTransaction),
                    ),
                  );
                }

                final dateKey = dateKeys[index - 1];
                return TransactionGroup(
                  title: dateKey,
                  transactions: groups[dateKey]!,
                  contextWalletId: wallet.id,
                );
              },
            ),
          ),
        );
      }),
    );
  }
}
