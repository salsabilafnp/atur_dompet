import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/navbar/navbar_controller.dart';
import 'package:atur_dompet/modules/auth/views/profile_page.dart';
import 'package:atur_dompet/modules/dashboard/views/home_page.dart';
import 'package:atur_dompet/modules/transactions/views/transaction_page.dart';
import 'package:atur_dompet/modules/wallets/views/wallet_page.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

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
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: Text(Dictionary.profile),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavbarController());
    final pages = <Widget>[
      const HomePage(),
      const TransactionsPage(),
      const WalletsPage(),
      const ProfilePage(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 600;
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
                      selectedLabelTextStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        fontWeight: FontWeight.normal,
                      ),
                      indicatorColor: Colors.black,
                    ),
                    const VerticalDivider(width: 2),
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
                      type: BottomNavigationBarType.shifting,
                      selectedItemColor: Colors.black,
                      unselectedItemColor: Colors.grey,
                      selectedFontSize: 11,
                      unselectedFontSize: 10,
                      selectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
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
                          icon: Icon(Icons.person_outline),
                          activeIcon: Icon(Icons.person),
                          label: Dictionary.profile,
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
