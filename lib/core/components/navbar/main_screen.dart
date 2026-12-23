import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/navbar/navbar_controller.dart';
import 'package:atur_dompet/modules/dashboard/views/home_page.dart';
import 'package:atur_dompet/modules/debts/views/debt_page.dart';
import 'package:atur_dompet/modules/transactions/views/transaction_page.dart';
import 'package:atur_dompet/modules/wallets/views/wallet_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const _destinations = [
    NavigationRailDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: Text(Dictionary.home),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.receipt_long_outlined),
      selectedIcon: Icon(Icons.receipt_long),
      label: Text(Dictionary.transactions),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.account_balance_wallet_outlined),
      selectedIcon: Icon(Icons.account_balance_wallet),
      label: Text(Dictionary.wallets),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.monetization_on_outlined),
      selectedIcon: Icon(Icons.monetization_on),
      label: Text(Dictionary.debts),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavbarController());
    final pages = <Widget>[
      const HomePage(),
      const TransactionsPage(),
      const WalletsPage(),
      const DebtsPage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 700;
        return Obx(() {
          final selectedIndex = controller.selectedIndex.value.clamp(
            0,
            pages.length - 1,
          );
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  if (isTablet) ...[
                    NavigationRail(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: controller.changeTabIndex,
                      labelType: NavigationRailLabelType.all,
                      destinations: _destinations,
                    ),
                    const VerticalDivider(width: 1),
                  ],
                  Expanded(
                    child: IndexedStack(index: selectedIndex, children: pages),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: isTablet
                ? null
                : Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.black, width: 2),
                      ),
                    ),
                    child: BottomNavigationBar(
                      currentIndex: selectedIndex,
                      onTap: controller.changeTabIndex,
                      type: BottomNavigationBarType.fixed,
                      selectedItemColor: Colors.black,
                      unselectedItemColor: Colors.grey,
                      showUnselectedLabels: true,
                      selectedFontSize: 11,
                      unselectedFontSize: 10,
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.home_outlined),
                          activeIcon: Icon(Icons.home),
                          label: Dictionary.home,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.receipt_long_outlined),
                          activeIcon: Icon(Icons.receipt_long),
                          label: Dictionary.transactions,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.account_balance_wallet_outlined),
                          activeIcon: Icon(Icons.account_balance_wallet),
                          label: Dictionary.wallets,
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.monetization_on_outlined),
                          activeIcon: Icon(Icons.monetization_on),
                          label: Dictionary.debts,
                        ),
                      ],
                    ),
                  ),
          );
        });
      },
    );
  }
}
