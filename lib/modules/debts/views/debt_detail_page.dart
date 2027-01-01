import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/currency_input_formatter.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/debt.dart';
import 'package:atur_dompet/core/models/debt_log.dart';
import 'package:atur_dompet/modules/debts/controllers/debt_controller.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Detail 1 hutang/piutang: ringkasan, riwayat pembayaran/cicilan, dan aksi
/// bayar/tagih, edit, hapus.
class DebtDetailPage extends StatefulWidget {
  final Debt debt;
  final DebtController controller;

  const DebtDetailPage({
    super.key,
    required this.debt,
    required this.controller,
  });

  @override
  State<DebtDetailPage> createState() => _DebtDetailPageState();
}

class _DebtDetailPageState extends State<DebtDetailPage> {
  final WalletController _walletC = Get.find<WalletController>();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchDebtLogs(widget.debt.id);
  }

  // Ambil data debt yang paling baru dari controller (sudah ter-update
  // setelah pembayaran/edit), fallback ke data awal kalau belum ketemu.
  Debt _currentDebt() {
    final all = [
      ...widget.controller.borrowDebts,
      ...widget.controller.lendLoans,
    ];
    return all.firstWhere(
      (d) => d.id == widget.debt.id,
      orElse: () => widget.debt,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final debt = _currentDebt();
        final isBorrow = debt.type == DebtType.borrow;
        final isPaid = debt.status == 'paid';
        final progress = debt.initialAmount == 0
            ? 0.0
            : (1 - (debt.remainingAmount / debt.initialAmount)).clamp(0.0, 1.0);
        final accentColor = isBorrow
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.tertiary;

        return Scaffold(
          appBar: CustomAppBar.standard(
            title: debt.personName,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditDebtDialog(context, debt),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _confirmDelete(context, debt),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isBorrow ? Dictionary.borrow : Dictionary.lend,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            color: isPaid
                                ? Theme.of(context).colorScheme.tertiary
                                : AppTheme.warning,
                            child: Text(
                              isPaid ? 'LUNAS' : 'BELUM LUNAS',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        FormatHelper.currencyFormatter.format(
                          debt.remainingAmount,
                        ),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: accentColor,
                        ),
                      ),
                      Text(
                        'dari ${FormatHelper.currencyFormatter.format(debt.initialAmount)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: Colors.grey[300],
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Jatuh tempo: ${DateFormat('dd MMMM yyyy').format(debt.dueDate)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      if (debt.note != null && debt.note!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          debt.note!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // Pay / Collect Button
                if (!isPaid)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      icon: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.white,
                      ),
                      label: Text(
                        isBorrow ? 'Bayar Cicilan' : 'Terima Pembayaran',
                        style: const TextStyle(color: Colors.white),
                      ),
                      onPressed: () => _showPayDialog(context, debt),
                    ),
                  ),
                const SizedBox(height: 20),

                // Repayment Logs
                Text(
                  Dictionary.debtLogs.toUpperCase(),
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 10),

                if (widget.controller.isLoading &&
                    widget.controller.currentDebtLogs.isEmpty)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  )
                else if (widget.controller.currentDebtLogs.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: Text('Belum ada riwayat pembayaran.')),
                  )
                else
                  ...widget.controller.currentDebtLogs.map(
                    (log) => _buildLogItem(context, debt, log),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogItem(BuildContext context, Debt debt, DebtLog log) {
    return InkWell(
      onTap: () => _showEditRepaymentDialog(context, debt, log),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Row(
          children: [
            const Icon(Icons.receipt_long_outlined, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('dd MMM yyyy').format(log.paymentDate),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  if (log.note != null && log.note!.isNotEmpty)
                    Text(
                      log.note!,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Text(
              FormatHelper.currencyFormatter.format(log.amount),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PAY / COLLECT =================
  void _showPayDialog(BuildContext context, Debt debt) {
    final amountC = TextEditingController(
      text: debt.remainingAmount.toInt().toString(),
    );
    final noteC = TextEditingController();
    DateTime paymentDate = DateTime.now();
    String? walletId;

    Get.bottomSheet(
      isScrollControlled: true,
      StatefulBuilder(
        builder: (context, setSheetState) {
          final allWallets = [
            ..._walletC.mainWallets,
            ..._walletC.savingsWallets,
          ];

          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.type == DebtType.borrow
                        ? 'Bayar Cicilan'
                        : 'Terima Pembayaran',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sisa tagihan: ${FormatHelper.currencyFormatter.format(debt.remainingAmount)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: amountC,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyInputFormatter(),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nominal Pembayaran',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),

                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: paymentDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null) {
                        setSheetState(() => paymentDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Pembayaran',
                        prefixIcon: Icon(Icons.calendar_month),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        DateFormat('dd MMMM yyyy').format(paymentDate),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  if (allWallets.isEmpty)
                    const Text(Dictionary.noWallet)
                  else
                    DropdownButtonFormField<String>(
                      initialValue: walletId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: debt.type == DebtType.borrow
                            ? 'Bayar dari Dompet'
                            : 'Terima ke Dompet',
                        prefixIcon: const Icon(
                          Icons.account_balance_wallet_outlined,
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      items: allWallets
                          .map(
                            (w) => DropdownMenuItem(
                              value: w.id,
                              child: Text(w.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setSheetState(() => walletId = val),
                    ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: noteC,
                    decoration: const InputDecoration(
                      labelText: Dictionary.notes,
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      onPressed: () async {
                        final rawAmount = amountC.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final amount = double.tryParse(rawAmount) ?? 0;

                        if (amount <= 0 || walletId == null) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }

                        final success = await widget.controller.payDebt(
                          debt: debt,
                          walletId: walletId!,
                          amount: amount,
                          paymentDate: paymentDate,
                          note: noteC.text.isEmpty ? null : noteC.text,
                        );

                        if (success) {
                          Get.back();
                          _walletC.fetchWallets();
                          CustomNotification.showSuccess(
                            Dictionary.succAddDebtLog,
                          );
                        } else {
                          CustomNotification.showError(
                            widget.controller.errorMessage ??
                                Dictionary.failAddDebtLog,
                          );
                        }
                      },
                      child: const Text(
                        Dictionary.saveBtn,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= EDIT REPAYMENT =================
  void _showEditRepaymentDialog(BuildContext context, Debt debt, DebtLog log) {
    final amountC = TextEditingController(text: log.amount.toInt().toString());
    final noteC = TextEditingController(text: log.note ?? '');
    DateTime paymentDate = log.paymentDate;

    Get.bottomSheet(
      isScrollControlled: true,
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Dictionary.editDebtLog,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: amountC,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyInputFormatter(),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nominal Pembayaran',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: paymentDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null) {
                        setSheetState(() => paymentDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Pembayaran',
                        prefixIcon: Icon(Icons.calendar_month),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        DateFormat('dd MMMM yyyy').format(paymentDate),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: noteC,
                    decoration: const InputDecoration(
                      labelText: Dictionary.notes,
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      onPressed: () async {
                        final rawAmount = amountC.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final amount = double.tryParse(rawAmount) ?? 0;

                        if (amount <= 0) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }

                        final success = await widget.controller.updateRepayment(
                          repayment: log,
                          amount: amount,
                          paymentDate: paymentDate,
                          note: noteC.text.isEmpty ? null : noteC.text,
                        );

                        if (success) {
                          Get.back();
                          CustomNotification.showSuccess(
                            Dictionary.succUpdateDebtLog,
                          );
                        } else {
                          CustomNotification.showError(
                            widget.controller.errorMessage ??
                                Dictionary.failUpdateDebtLog,
                          );
                        }
                      },
                      child: const Text(
                        Dictionary.updateBtn,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= EDIT DEBT =================
  void _showEditDebtDialog(BuildContext context, Debt debt) {
    final nameC = TextEditingController(text: debt.personName);
    final amountC = TextEditingController(
      text: debt.remainingAmount.toInt().toString(),
    );
    final noteC = TextEditingController(text: debt.note ?? '');
    DateTime dueDate = debt.dueDate;

    Get.bottomSheet(
      isScrollControlled: true,
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Dictionary.editDebts,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: nameC,
                    enabled: false, // nama tidak diubah lewat endpoint ini
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: amountC,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      CurrencyInputFormatter(),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Sisa Tagihan',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (picked != null) {
                        setSheetState(() => dueDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Jatuh Tempo',
                        prefixIcon: Icon(Icons.calendar_month),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(DateFormat('dd MMMM yyyy').format(dueDate)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: noteC,
                    decoration: const InputDecoration(
                      labelText: Dictionary.notes,
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      onPressed: () async {
                        final rawAmount = amountC.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final amount = double.tryParse(rawAmount) ?? 0;

                        final success = await widget.controller.updateDebt(
                          debt: debt,
                          personName: debt.personName,
                          amount: amount,
                          dueDate: dueDate,
                          note: noteC.text.isEmpty ? null : noteC.text,
                        );

                        if (success) {
                          Get.back();
                          CustomNotification.showSuccess(
                            Dictionary.succUpdateDebts,
                          );
                        } else {
                          CustomNotification.showError(
                            widget.controller.errorMessage ??
                                Dictionary.failUpdateDebts,
                          );
                        }
                      },
                      child: const Text(
                        Dictionary.updateBtn,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ================= DELETE =================
  void _confirmDelete(BuildContext context, Debt debt) {
    Get.defaultDialog(
      title: Dictionary.deleteDebts,
      middleText: Dictionary.deleteDebtsDialog,
      textConfirm: Dictionary.deleteBtn,
      textCancel: Dictionary.cancelBtn,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () async {
        Get.back();
        final success = await widget.controller.deleteDebt(debt.id);
        if (!context.mounted) return;
        if (success) {
          Navigator.of(context).pop();
          CustomNotification.showSuccess(Dictionary.succDelDebts);
        } else if (!success) {
          CustomNotification.showError(
            widget.controller.errorMessage ?? Dictionary.failDelDebts,
          );
        }
      },
    );
  }
}
