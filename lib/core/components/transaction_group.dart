import 'package:atur_dompet/core/components/transaction_row.dart';
import 'package:atur_dompet/core/models/transaction.dart';
import 'package:material_ui/material_ui.dart';

class TransactionGroup extends StatelessWidget {
  final String title;
  final List<Transaction> transactions;
  final String? contextWalletId;

  const TransactionGroup({
    super.key,
    required this.title,
    required this.transactions,
    this.contextWalletId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header tanggal
        Container(
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.black, width: 3)),
          ),
          padding: const EdgeInsets.only(bottom: 5),
          margin: const EdgeInsets.only(bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),

        // Daftar transaksi, 2 kolom di tablet
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              final columns = constraints.maxWidth >= 720 ? 2 : 1;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing / 2,
                children: [
                  for (final trx in transactions)
                    SizedBox(
                      width: width,
                      child: TransactionRow(
                        trx: trx,
                        contextWalletId: contextWalletId,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
