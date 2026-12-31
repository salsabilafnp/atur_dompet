import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/app_bottom_sheet.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/components/section_tab.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WalletsPage extends StatefulWidget {
  const WalletsPage({super.key});

  @override
  State<WalletsPage> createState() => _WalletsPageState();
}

class _WalletsPageState extends State<WalletsPage>
    with SingleTickerProviderStateMixin {
  final WalletController controller = Get.find<WalletController>();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Mendengarkan perubahan index saat user swipe TabBarView
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.wallets),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.savingsWallets.isEmpty &&
            controller.mainWallets.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: AnimatedBuilder(
                    animation: _tabController.animation!,
                    builder: (context, _) {
                      // .round() membuat tab langsung berpindah begitu swipe melewati setengah layar
                      final activeIndex = _tabController.animation!.value
                          .round();
                      return SectionTab<int>(
                        selectedValue: activeIndex,
                        onChanged: (value) {
                          _tabController.animateTo(value);
                        },
                        items: const [
                          SectionTabItem(
                            value: 0,
                            label: 'Dompet Utama',
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                          SectionTabItem(
                            value: 1,
                            label: 'Tabungan',
                            icon: Icons.savings_outlined,
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildWalletTab(
                        context,
                        wallets: controller.mainWallets,
                        hasShadow: true,
                      ),
                      _buildWalletTab(
                        context,
                        wallets: controller.savingsWallets,
                        hasShadow: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showWalletDialog(context),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_card_outlined),
        label: Text(Dictionary.addWalletBtn),
      ),
    );
  }

  // Wallet Tab
  Widget _buildWalletTab(
    BuildContext context, {
    required List<Wallet> wallets,
    required bool hasShadow,
  }) {
    return RefreshIndicator(
      onRefresh: controller.fetchWallets,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          if (wallets.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text(Dictionary.noWallet)),
            )
          else
            _buildWalletList(context, wallet: wallets, hasShadow: hasShadow),
        ],
      ),
    );
  }

  // BUILD LIST
  Widget _buildWalletList(
    BuildContext context, {
    required List<Wallet> wallet,
    required bool hasShadow,
  }) {
    if (wallet.isEmpty) {
      return const Center(child: Text(Dictionary.noWallet));
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        boxShadow: hasShadow
            ? const [BoxShadow(color: Colors.grey, offset: Offset(4, 4))]
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: wallet.map((wallet) {
          final color = CategoryHelper.hexToColor(wallet.color);

          double posLimit = wallet.pos ?? 0.0;
          Color limitColor = Colors.black;

          if (posLimit == 0) {
            limitColor = Colors.blueGrey;
          } else if (wallet.balance > posLimit) {
            limitColor = Colors.red;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: InkWell(
              onTap: () =>
                  Get.toNamed(RouteNames.walletDetail, arguments: wallet),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          wallet.name.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: wallet.color != null ? color : Colors.black,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "${FormatHelper.currencyFormatter.format(wallet.balance)} / ${FormatHelper.currencyFormatter.format(posLimit)}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: limitColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // POPUP MENU (MORE VERTICAL)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.black),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero, // Gaya RawBlock
                      side: BorderSide(color: Colors.black, width: 2),
                    ),
                    onSelected: (String value) {
                      if (value == 'edit') {
                        _showWalletDialog(context, wallet: wallet);
                      } else if (value == 'delete') {
                        _confirmDelete(wallet);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit,
                              color: Colors.black,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(Dictionary.editBtn),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              Dictionary.deleteBtn,
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // DIALOG Create/Update
  void _showWalletDialog(BuildContext context, {Wallet? wallet}) {
    final isEdit = wallet != null;

    final nameController = TextEditingController(
      text: isEdit ? wallet.name : '',
    );
    final initBalanceController = TextEditingController(
      text: isEdit ? wallet.balance.toStringAsFixed(0) : '',
    );
    final posController = TextEditingController(
      text: isEdit ? wallet.pos!.toStringAsFixed(0) : '',
    );
    var selectedType = (isEdit ? wallet.type : 'main').obs;
    var selectedColor =
        (isEdit
                ? CategoryHelper.hexToColor(wallet.color)
                : CategoryHelper.availableColors.first)
            .obs;

    AppBottomSheet.show(
      isScrollable: true,
      context: context,
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEdit ? Dictionary.editWallet : Dictionary.addWallet,
              style: Get.textTheme.headlineSmall,
            ),
            const SizedBox(height: 15),

            // Input Name
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: Dictionary.walletName,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Input Initial Balance
            TextField(
              controller: initBalanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                labelText: Dictionary.initialBalance,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // INPUT POS LIMIT
            TextField(
              controller: posController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                labelText: Dictionary.posLimit,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Type (Main / Savings)
            SectionTab<String>(
              selectedValue: selectedType.value,
              onChanged: (value) => selectedType.value = value,
              items: const [
                SectionTabItem(
                  value: 'main',
                  label: Dictionary.main,
                  icon: Icons.account_balance_wallet_outlined,
                ),
                SectionTabItem(
                  value: 'savings',
                  label: Dictionary.savings,
                  icon: Icons.savings_outlined,
                ),
              ],
            ),
            const SizedBox(height: 15),

            // Color
            const Text(
              Dictionary.selectColor,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: CategoryHelper.availableColors.map((color) {
                final isSelected = selectedColor.value == color;
                return InkWell(
                  onTap: () => selectedColor.value = color,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 15),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                onPressed: controller.isLoading.value
                    ? null
                    : () {
                        if (nameController.text.isEmpty ||
                            initBalanceController.text.isEmpty) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }

                        // parse balance
                        double parsedBalance =
                            double.tryParse(initBalanceController.text) ?? 0.0;
                        double parsedPos =
                            double.tryParse(posController.text) ?? 0.0;

                        // Convert to hex
                        final hexColor = CategoryHelper.colorToHex(
                          selectedColor.value,
                        );

                        if (isEdit) {
                          // EDIT
                          controller.updateWallet(
                            wallet.id,
                            newName: nameController.text.trim(),
                            newType: selectedType.value,
                            newBalance: parsedBalance,
                            newPos: parsedPos,
                            newColor: hexColor,
                          );
                        } else {
                          // CREATE
                          controller.addWallet(
                            name: nameController.text.trim(),
                            type: selectedType.value,
                            balance: parsedBalance,
                            pos: parsedPos,
                            color: hexColor,
                          );
                        }
                      },
                child: controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        isEdit ? Dictionary.updateBtn : Dictionary.saveBtn,
                        style: const TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // DIALOG DELETE
  void _confirmDelete(Wallet wallet) {
    Get.defaultDialog(
      title: Dictionary.deleteWallet,
      middleText: '${Dictionary.deleteWalletDialog} - ${wallet.name}',
      textConfirm: Dictionary.deleteBtn,
      textCancel: Dictionary.cancelBtn,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.removeWallet(wallet.id);
      },
    );
  }
}
