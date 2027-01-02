import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/app_bottom_sheet.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/components/section_tab.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class WalletFormSheet {
  WalletFormSheet._();

  static void show(
    BuildContext context, {
    required WalletController controller,
    Wallet? wallet,
  }) {
    final isEdit = wallet != null;

    final nameController = TextEditingController(
      text: isEdit ? wallet.name : '',
    );
    final initBalanceController = TextEditingController(
      text: isEdit ? wallet.balance.toStringAsFixed(0) : '',
    );
    final posController = TextEditingController(
      text: isEdit ? (wallet.pos ?? 0).toStringAsFixed(0) : '',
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
            // Title
            Text(
              isEdit ? Dictionary.editWallet : Dictionary.addWallet,
              style: Get.textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),

            // Wallet Name
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: Dictionary.walletName,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Wallet Type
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
            const SizedBox(height: 12),

            // Initial Balance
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
            const SizedBox(height: 12),

            // POS Limit
            TextField(
              controller: posController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                prefixText: 'Rp ',
                hintText: '0',
                labelText: selectedType.value == 'savings'
                    ? Dictionary.posTarget
                    : Dictionary.posLimit,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Color Selection
            const Text(
              Dictionary.selectColor,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: CategoryHelper.availableColors.map((color) {
                final isSelected = selectedColor.value == color;
                return InkWell(
                  onTap: () => selectedColor.value = color,
                  child: Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Save / Update Button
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

                        final parsedBalance =
                            double.tryParse(initBalanceController.text) ?? 0.0;
                        final parsedPos =
                            double.tryParse(posController.text) ?? 0.0;
                        final hexColor = CategoryHelper.colorToHex(
                          selectedColor.value,
                        );

                        if (isEdit) {
                          controller.updateWallet(
                            wallet.id,
                            newName: nameController.text.trim(),
                            newType: selectedType.value,
                            newBalance: parsedBalance,
                            newPos: parsedPos,
                            newColor: hexColor,
                          );
                        } else {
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

  static void confirmDelete({
    required WalletController controller,
    required Wallet wallet,
    VoidCallback? onAfterDelete,
  }) {
    Get.defaultDialog(
      title: Dictionary.deleteWallet,
      middleText: '${Dictionary.deleteWalletDialog} - ${wallet.name}',
      textConfirm: Dictionary.deleteBtn,
      textCancel: Dictionary.cancelBtn,
      cancelTextColor: Colors.black,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.removeWallet(wallet.id);
        onAfterDelete?.call();
      },
    );
  }
}
