import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/modules/auth/controller/auth_controller.dart';
import 'package:atur_dompet/modules/dashboard/controllers/home_controller.dart';
import 'package:atur_dompet/modules/dashboard/views/report_export_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAppBar {
  // Greeting
  static String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Morning';
    } else if (hour >= 12 && hour < 18) {
      return 'Hi';
    } else {
      return 'Night';
    }
  }

  // HOME
  static PreferredSizeWidget home() {
    final AuthController authC = Get.find<AuthController>();

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: Obx(() {
        final nickname = authC.userProfile.value?.nickname ?? 'User';
        final greeting = _getGreeting();

        return Text(
          '$greeting, $nickname 👋',
          style: Get.textTheme.headlineLarge,
        );
      }),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2.0),
        child: Container(color: Colors.black, height: 2.0),
      ),
      actions: [
        // Settings
        PopupMenuButton<String>(
          icon: const Icon(Icons.settings, color: Colors.black),
          offset: const Offset(0, 45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero, // Gaya RawBlock
            side: const BorderSide(color: Colors.black, width: 2),
          ),
          onSelected: (value) {
            switch (value) {
              case 'profile':
                Get.toNamed(RouteNames.profile);
                break;
              case 'reminder':
                _showSetReminderDialog();
                break;
            }
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline, color: Colors.black),
                  SizedBox(width: 10),
                  Text(Dictionary.profile),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'reminder',
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: Colors.black,
                  ),
                  SizedBox(width: 10),
                  Text(Dictionary.setReminderBtn),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // SUMMARY
  static PreferredSizeWidget summary(
    BuildContext context, {
    required HomeController controller,
  }) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: true,
      title: Obx(
        () => Container(
          height: 35,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.black, width: 3),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SummaryTab(
                  label: Dictionary.analysis,
                  icon: Icons.pie_chart,
                  selected: controller.breakdownTab.value,
                  showDivider: true,
                  onTap: () => controller.setBreakdownTab(true),
                ),
              ),
              Expanded(
                child: _SummaryTab(
                  label: Dictionary.trends,
                  icon: Icons.show_chart,
                  selected: !controller.breakdownTab.value,
                  onTap: () => controller.setBreakdownTab(false),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.picture_as_pdf, color: Colors.black),
          onPressed: () {
            showDialog<void>(
              context: context,
              builder: (_) => ReportExportDialog(
                transactions: controller.trxC.allTransactions.toList(),
                savingsWalletIds: controller.walletC.savingsWallets
                    .map((wallet) => wallet.id)
                    .toSet(),
              ),
            );
          },
        ),
        const SizedBox(width: 10),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2.0),
        child: Container(color: Colors.black, height: 2.0),
      ),
    );
  }

  // TRANSACTIONS, WALLETS, & DEBTS (Center Title)
  static PreferredSizeWidget standard({
    required String title,
    List<Widget>? actions,
  }) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: true,
      title: Text(title, style: Get.textTheme.headlineLarge),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(2.0),
        child: Container(color: Colors.black, height: 2.0),
      ),
    );
  }

  // Helper: Dialog Set Reminder
  static void _showSetReminderDialog() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: Get.context!,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
    );

    if (pickedTime != null) {
      Get.snackbar(
        "Reminder Disimpan",
        "Kamu akan diingatkan mencatat keuangan setiap pukul ${pickedTime.format(Get.context!)}",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

// Summary Tab Widget
class _SummaryTab extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  const _SummaryTab({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Colors.black : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: showDivider
                ? const Border(right: BorderSide(color: Colors.black, width: 3))
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null)
                Icon(
                  icon,
                  color: selected ? Colors.white : Colors.black,
                  size: 20,
                ),
              const SizedBox(width: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: selected ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
