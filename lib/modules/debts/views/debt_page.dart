import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/currency_input_formatter.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/components/section_tab.dart';
import 'package:atur_dompet/core/models/debt.dart';
import 'package:atur_dompet/modules/debts/controllers/debt_controller.dart';
import 'package:atur_dompet/modules/debts/views/debt_detail_page.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// - Tab "Hutang" (DebtType.borrow): uang yang KITA pinjam dari orang lain.
/// - Tab "Piutang" (DebtType.lend): uang yang KITA pinjamkan ke orang lain.
class DebtsPage extends StatefulWidget {
  const DebtsPage({super.key});

  @override
  State<DebtsPage> createState() => _DebtsPageState();
}

class _DebtsPageState extends State<DebtsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final DebtController _controller = DebtController();
  final WalletController _walletC = Get.find<WalletController>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _controller.fetchAllDebts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _controller.dispose();
    super.dispose();
  }

  String get _currentType =>
      _tabController.index == 0 ? DebtType.borrow : DebtType.lend;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.debts),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: AnimatedBuilder(
              animation: _tabController.animation!,
              builder: (context, _) {
                final activeIndex = _tabController.animation!.value.round();
                return SectionTab<int>(
                  selectedValue: activeIndex,
                  onChanged: (index) {
                    _tabController.animateTo(index);
                  },
                  items: [
                    SectionTabItem(
                      value: 0,
                      label: Dictionary.borrow,
                      icon: Icons.call_made,
                    ),
                    SectionTabItem(
                      value: 1,
                      label: Dictionary.lend,
                      icon: Icons.call_received,
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDebtList(_controller.borrowDebts, DebtType.borrow),
                    _buildDebtList(_controller.lendLoans, DebtType.lend),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.grey, offset: Offset(4, 4)),
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.add, color: Colors.white, size: 30),
          tooltip: Dictionary.addDebts,
          onPressed: () => _showAddDebtSheet(context),
        ),
      ),
    );
  }

  Widget _buildDebtList(List<Debt> debts, String type) {
    if (_controller.isLoading && debts.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.black),
      );
    }

    if (debts.isEmpty) {
      return Center(
        child: Text(
          type == DebtType.borrow ? Dictionary.noDebt : Dictionary.noLoan,
        ),
      );
    }

    return RefreshIndicator(
      color: Colors.black,
      onRefresh: _controller.fetchAllDebts,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(15, 0, 15, 90),
        itemCount: debts.length,
        itemBuilder: (context, index) => _buildDebtCard(debts[index]),
      ),
    );
  }

  Widget _buildDebtCard(Debt debt) {
    final isPaid = debt.status == 'paid';
    final progress = debt.initialAmount == 0
        ? 0.0
        : (1 - (debt.remainingAmount / debt.initialAmount)).clamp(0.0, 1.0);
    final isBorrow = debt.type == DebtType.borrow;
    final accentColor = isBorrow
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.tertiary;
    final now = DateTime.now();
    final isOverdue =
        !isPaid &&
        debt.dueDate.isBefore(DateTime(now.year, now.month, now.day));

    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => DebtDetailPage(debt: debt, controller: _controller),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: accentColor,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Icon(
                      isBorrow ? Icons.call_made : Icons.call_received,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.personName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Jatuh tempo: ${DateFormat('dd MMM yyyy').format(debt.dueDate)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isOverdue
                                ? Theme.of(context).colorScheme.error
                                : Colors.grey,
                            fontWeight: isOverdue
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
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
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.grey[300],
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Sisa',
                    style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  ),
                  Text(
                    FormatHelper.currencyFormatter.format(debt.remainingAmount),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontFamily: 'monospace',
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= ADD DEBT FORM =================
  void _showAddDebtSheet(BuildContext context) {
    final nameC = TextEditingController();
    final amountC = TextEditingController();
    final noteC = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 30));
    String? walletId;
    final type = _currentType;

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
                    type == DebtType.borrow
                        ? Dictionary.addDebts
                        : Dictionary.addDebts,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    type == DebtType.borrow
                        ? 'Catat uang yang kamu pinjam dari seseorang.'
                        : 'Catat uang yang kamu pinjamkan ke seseorang.',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 15),

                  TextField(
                    controller: nameC,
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
                    decoration: InputDecoration(
                      labelText: type == DebtType.borrow
                          ? 'Jumlah Dipinjam'
                          : 'Jumlah Dipinjamkan',
                      prefixIcon: const Icon(Icons.payments_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Due Date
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

                  // Wallet dropdown (source fund)
                  if (allWallets.isEmpty)
                    const Text(Dictionary.noWallet)
                  else
                    DropdownButtonFormField<String>(
                      initialValue: walletId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: type == DebtType.borrow
                            ? 'Dompet Penerima Dana'
                            : 'Dompet Sumber Dana',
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

                        if (nameC.text.isEmpty ||
                            amount <= 0 ||
                            walletId == null) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }

                        final success = await _controller.addDebtRecord(
                          type: type,
                          personName: nameC.text,
                          amount: amount,
                          dueDate: dueDate,
                          walletId: walletId!,
                          note: noteC.text.isEmpty ? null : noteC.text,
                        );

                        if (success) {
                          Get.back();
                          _walletC.fetchWallets();
                          CustomNotification.showSuccess(
                            Dictionary.succAddDebts,
                          );
                        } else {
                          CustomNotification.showError(
                            _controller.errorMessage ?? Dictionary.failAddDebts,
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
}
