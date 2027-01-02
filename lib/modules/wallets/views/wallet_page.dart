import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/section_tab.dart';
import 'package:atur_dompet/core/models/wallet.dart';
import 'package:atur_dompet/modules/wallets/controllers/wallet_controller.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_card.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_form_sheet.dart';
import 'package:atur_dompet/modules/wallets/views/components/wallet_summary_card.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Tab Selector
                  AnimatedBuilder(
                    animation: _tabController.animation!,
                    builder: (context, _) {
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
                            label: Dictionary.main,
                            icon: Icons.account_balance_wallet_outlined,
                          ),
                          SectionTabItem(
                            value: 1,
                            label: Dictionary.savings,
                            icon: Icons.savings_outlined,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // 2. Tab Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildWalletTab(
                          context,
                          wallets: controller.mainWallets,
                          summaryLabel: Dictionary.totalMain,
                          summaryDesc: Dictionary.availableLiquidity,
                          actionLabel: Dictionary.transfer,
                          actionIcon: Icons.swap_horiz,
                        ),
                        _buildWalletTab(
                          context,
                          wallets: controller.savingsWallets,
                          summaryLabel: Dictionary.totalSavings,
                          summaryDesc: Dictionary.allocatedFunds,
                          actionLabel: Dictionary.topUp,
                          actionIcon: Icons.add,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.black, width: 2),
          boxShadow: const [
            BoxShadow(color: Colors.grey, offset: Offset(4, 4)),
          ],
        ),
        child: IconButton(
          onPressed: () =>
              WalletFormSheet.show(context, controller: controller),
          icon: Icon(Icons.add_card_outlined, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildWalletTab(
    BuildContext context, {
    required List<Wallet> wallets,
    required String summaryLabel,
    required String summaryDesc,
    required String actionLabel,
    required IconData actionIcon,
  }) {
    final totalBalance = wallets.fold<double>(
      0.0,
      (sum, item) => sum + item.balance,
    );

    return RefreshIndicator(
      color: Colors.black,
      onRefresh: controller.fetchWallets,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Wallet Summary
          WalletSummaryCard(
            label: summaryLabel,
            description: summaryDesc,
            totalBalance: totalBalance,
            activeCount: wallets.length,
            onBtnTap: () => Get.toNamed(
              RouteNames.addTransaction,
              arguments: {'type': TransactionType.transfer},
            ),
            actionLabel: actionLabel,
            actionIcon: actionIcon,
          ),
          const SizedBox(height: 12),

          // Wallet List / Grid
          if (wallets.isEmpty)
            const Center(child: Text(Dictionary.noWallet))
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 12.0;
                final columns = constraints.maxWidth >= 600 ? 2 : 1;
                final width =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final w in wallets)
                      SizedBox(
                        width: width,
                        child: WalletCard(
                          wallet: w,
                          onTap: () => Get.toNamed(
                            RouteNames.walletDetail,
                            arguments: w,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
