import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/app_bottom_sheet.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/scroll_to_top.dart';
import 'package:atur_dompet/core/components/transaction_row.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class TransactionsPage extends GetView<TransactionController> {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(
        title: Dictionary.transactions,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: Dictionary.categories,
            onPressed: () {
              Get.toNamed(RouteNames.category);
            },
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SEARCH BAR & FILTERS
            Row(
              children: [
                // Search Input
                Expanded(
                  child: TextField(
                    controller: controller.searchTextController,
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: Dictionary.searchTransaction,
                      prefixIcon: const Icon(Icons.search, color: Colors.black),
                      suffixIcon: Obx(
                        () => controller.searchQuery.value.isEmpty
                            ? const SizedBox.shrink()
                            : IconButton(
                                tooltip: Dictionary.clearBtn,
                                icon: const Icon(Icons.clear),
                                onPressed: controller.clearSearchQuery,
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Dropdown Filter Date
                InkWell(
                  onTap: () => _showFilterPopup(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Icon(
                      Icons.filter_list,
                      size: 25,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Filter Buttons
            Obx(
              () => Row(
                children: [
                  _buildFilterBtn(Dictionary.all),
                  const SizedBox(width: 8),
                  _buildFilterBtn(Dictionary.expense),
                  const SizedBox(width: 8),
                  _buildFilterBtn(Dictionary.income),
                  const SizedBox(width: 8),
                  _buildFilterBtn(Dictionary.transfer),
                ],
              ),
            ),
            SizedBox(height: 12),

            // 2. TRANSACTIONS LIST
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.allTransactions.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.black),
                  );
                }

                final groups = controller.groupedTransactions;
                final categories = controller.allCategories;

                if (groups.isEmpty) {
                  return Center(child: Text(Dictionary.noTransaction));
                }

                if (categories.isEmpty) {
                  return Column(
                    children: [
                      SizedBox(height: 12),
                      const Text(Dictionary.noCategory),

                      SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Get.toNamed(RouteNames.category),
                          icon: const Icon(Icons.category_outlined),
                          label: Text(
                            Dictionary.manageCategories.toUpperCase(),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ScrollToTop(
                  builder: (scrollController) => RefreshIndicator(
                    color: Colors.black,
                    onRefresh: controller.fetchTransactions,
                    child: ListView.builder(
                      controller: scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: groups.keys.length,
                      itemBuilder: (context, index) {
                        final dateKey = groups.keys.elementAt(index);
                        final trxs = groups[dateKey]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Group Header
                            Container(
                              decoration: const BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.black,
                                    width: 3,
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.only(bottom: 5),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                dateKey.toUpperCase(),
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                            ),

                            // Group List Box
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  const spacing = 8.0;
                                  final columns = constraints.maxWidth >= 720
                                      ? 2
                                      : 1;
                                  final width =
                                      (constraints.maxWidth -
                                          spacing * (columns - 1)) /
                                      columns;

                                  return Wrap(
                                    spacing: spacing,
                                    runSpacing: spacing / 2,
                                    children: [
                                      for (final trx in trxs)
                                        SizedBox(
                                          width: width,
                                          child: TransactionRow(trx: trx),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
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
          icon: const Icon(Icons.add, color: Colors.white),
          tooltip: Dictionary.addTransaction,
          onPressed: () => Get.toNamed(RouteNames.addTransaction),
        ),
      ),
    );
  }

  // Filter Button
  Widget _buildFilterBtn(String title) {
    final isSelected = controller.selectedFilter.value == title;
    return InkWell(
      onTap: () => controller.setSelectedFilter(title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          border: Border.all(color: Colors.black, width: 2),
        ),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  // Filter Button
  void _showFilterPopup(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Dictionary.filter,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),

          // DATE
          Text(
            Dictionary.filterByDate,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Obx(
            () => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildChipFilter(
                  Dictionary.today,
                  controller.selectedDateFilter.value == FilterRange.today,
                  () => controller.setDateFilter(FilterRange.today),
                ),
                _buildChipFilter(
                  Dictionary.sevenDays,
                  controller.selectedDateFilter.value == FilterRange.thisWeek,
                  () => controller.setDateFilter(FilterRange.thisWeek),
                ),
                _buildChipFilter(
                  Dictionary.thisMonth,
                  controller.selectedDateFilter.value == FilterRange.thisMonth,
                  () => controller.setDateFilter(FilterRange.thisMonth),
                ),
                _buildChipFilter(
                  Dictionary.allTime,
                  controller.selectedDateFilter.value == FilterRange.allTime,
                  () => controller.setDateFilter(FilterRange.allTime),
                ),
                _buildChipFilter(
                  Dictionary.customDate,
                  controller.selectedDateFilter.value == FilterRange.custom,
                  () async {
                    final DateTimeRange? picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Colors.black,
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );

                    if (picked != null) {
                      controller.setCustomDateRange(picked.start, picked.end);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CATEGORY
          Text(
            Dictionary.filterByCategory,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final categories = controller.allCategories;

            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                // All Categories
                _buildChipFilter(
                  Dictionary.all,
                  controller.selectedCategoryFilter.value.isEmpty,
                  () => controller.setCategoryFilter(''),
                  borderColor: Colors.black,
                ),

                // Render daftar kategori yang tersedia
                ...categories.map((cat) {
                  Color customBorderColor;
                  final type = cat.type.toLowerCase();

                  if (type == 'expense') {
                    customBorderColor = Colors.red;
                  } else if (type == 'income') {
                    customBorderColor = Colors.green;
                  } else if (type == 'transfer') {
                    customBorderColor = Colors.blue;
                  } else {
                    customBorderColor = Colors.black;
                  }

                  return _buildChipFilter(
                    cat.name.capitalizeFirst,
                    controller.selectedCategoryFilter.value == cat.id,
                    () => controller.setCategoryFilter(cat.id),
                    borderColor: customBorderColor,
                  );
                }),
              ],
            );
          }),
          const SizedBox(height: 16),

          // Reset Filter
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
              onPressed: () {
                controller.resetFilters();
                Get.back();
              },
              child: const Text(
                Dictionary.resetFilter,
                style: TextStyle(color: Colors.black),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Apply Filter
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              onPressed: () => Get.back(),
              child: const Text(
                Dictionary.applyFilter,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipFilter(
    String title,
    bool isSelected,
    VoidCallback onTap, {
    Color borderColor = Colors.black,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.black : borderColor,
            width: 2,
          ),
        ),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
