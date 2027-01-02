import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/currency_input_formatter.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/config/utils/route.dart';
import 'package:atur_dompet/core/components/app_bottom_sheet.dart';
import 'package:atur_dompet/core/components/chart/category_table.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/square_button.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/modules/categories/controllers/category_controller.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class BudgetSettingPage extends GetView<CategoryController> {
  const BudgetSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.budgetSetting),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.expenseCategories.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }

        // Budget Summary
        final overallBudget = controller.overallMonthlyBudget.value;
        final allocated = controller.totalAllocatedToCategories;
        final hasBudget = overallBudget > 0;
        final allocationRatio = hasBudget
            ? allocated / overallBudget
            : (allocated > 0 ? 1.0 : 0.0);
        final allocationPercentage = hasBudget
            ? '${(allocationRatio * 100).round()}%'
            : '—';
        final isOverBudget = allocated > overallBudget;

        // Refreshable ListView
        return RefreshIndicator(
          color: Colors.black,
          onRefresh: () async {
            await controller.fetchCategories();
            await controller.fetchOverallBudget();
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                children: [
                  // Overall Budget Card
                  _buildOverallBudgetCard(
                    context,
                    overallBudget: overallBudget,
                    allocated: allocated,
                    allocationRatio: allocationRatio,
                    allocationPercentage: allocationPercentage,
                    isOverBudget: isOverBudget,
                  ),
                  const SizedBox(height: 20),
                  // Expense Categories
                  _buildExpenseCategories(context),
                ],
              ),
            ),
          ),
        );
      }),
      bottomNavigationBar: context.isPhone
          ? null
          : Container(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(RouteNames.category),
                  icon: const Icon(Icons.category_outlined),
                  label: Text(Dictionary.manageCategories.toUpperCase()),
                ),
              ),
            ),
      floatingActionButton: context.isPhone
          ? Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.black, width: 2),
                boxShadow: const [
                  BoxShadow(color: Colors.grey, offset: Offset(4, 4)),
                ],
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.category_outlined,
                  color: Colors.white,
                  size: 30,
                ),
                tooltip: Dictionary.manageCategories,
                onPressed: () => Get.toNamed(RouteNames.category),
              ),
            )
          : null,
    );
  }

  // Overall Budget Card
  Widget _buildOverallBudgetCard(
    BuildContext context, {
    required double overallBudget,
    required double allocated,
    required double allocationRatio,
    required String allocationPercentage,
    required bool isOverBudget,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Overall Budget
          Row(
            children: [
              Expanded(
                child: Text(
                  Dictionary.overallMonthlyBudget.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SquareButton(
                onClick: () =>
                    _showSetOverallBudgetDialog(context, overallBudget),
                icon: Icons.edit,
                tooltip: Dictionary.editBtn,
              ),
            ],
          ),
          Text(
            FormatHelper.currencyFormatter.format(overallBudget),
            style: AppTheme.monoTextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            children: [
              Text(
                FormatHelper.currencyFormatter.format(allocated),
                style: AppTheme.monoTextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                Dictionary.allocatedToCategories,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 20,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: allocationRatio.clamp(0.0, 1.0).toDouble(),
                      child: ColoredBox(
                        color: isOverBudget ? Colors.red : Colors.black,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                allocationPercentage,
                style: AppTheme.monoTextStyle(
                  fontWeight: FontWeight.bold,
                  color: isOverBudget ? Colors.red : Colors.black,
                ),
              ),
            ],
          ),
          if (isOverBudget) ...[
            const SizedBox(height: 10),
            Text(
              '${Dictionary.overBudget} (+${FormatHelper.currencyFormatter.format(allocated - overallBudget)})',
              style: AppTheme.monoTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Expense Categories List
  Widget _buildExpenseCategories(BuildContext context) {
    final categories = controller.expenseCategories;

    return CategoryTableCard(
      leftHeader: Dictionary.expenseCategory,
      rightHeader: '${categories.length} ${Dictionary.categories}',
      emptyWidget: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Text(Dictionary.noCategory),
      ),
      rows: categories.asMap().entries.map((entry) {
        final category = entry.value;
        final isLast = entry.key == categories.length - 1;

        return CategoryTableRow(
          name: category.name,
          icon: category.icon,
          color: CategoryHelper.hexToColor(category.color),
          amount: category.monthlyLimit ?? 0,
          showDivider: !isLast,
          showArrow: true,
          onTap: () => _showSetCategoryLimitDialog(context, category),
        );
      }).toList(),
    );
  }

  // ================= DIALOG: Overall Budget =================
  void _showSetOverallBudgetDialog(BuildContext context, double current) {
    final amountC = TextEditingController(
      text: current == 0 ? '' : current.toInt().toString(),
    );

    AppBottomSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.black, width: 3)),
            ),
            child: Text(
              Dictionary.overallMonthlyBudget.toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: amountC,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CurrencyInputFormatter(),
            ],
            decoration: const InputDecoration(
              labelText: 'Budget Bulanan',
              prefixText: 'Rp ',
              filled: true,
              fillColor: Color(0xFFF0F0F0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 3),
                borderRadius: BorderRadius.zero,
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 5),
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.black54,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.black, width: 3),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                onPressed: controller.isBudgetLoading.value
                    ? null
                    : () async {
                        final raw = amountC.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final amount = double.tryParse(raw) ?? 0;

                        final saved = await controller.setOverallBudget(amount);
                        if (saved) Get.back();
                      },
                child: controller.isBudgetLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        Dictionary.saveBtn,
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= DIALOG: Allocation per Category =================
  void _showSetCategoryLimitDialog(
    BuildContext context,
    CategoryTransaction category,
  ) {
    final amountC = TextEditingController(
      text: category.monthlyLimit == null || category.monthlyLimit == 0
          ? ''
          : category.monthlyLimit!.toInt().toString(),
    );

    AppBottomSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: CategoryHelper.hexToColor(category.color),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  CategoryHelper.getIconData(category.icon),
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.name.toUpperCase(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Colors.black, thickness: 3, height: 3),
          const SizedBox(height: 15),
          TextField(
            controller: amountC,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              CurrencyInputFormatter(),
            ],
            decoration: const InputDecoration(
              labelText: Dictionary.categoryLimit,
              prefixText: 'Rp ',
              filled: true,
              fillColor: Color(0xFFF0F0F0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 3),
                borderRadius: BorderRadius.zero,
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.black, width: 5),
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Obx(
              () => ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.black54,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.black, width: 3),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                onPressed: controller.isLoading.value
                    ? null
                    : () async {
                        final raw = amountC.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final amount = double.tryParse(raw);

                        await controller.editCategory(
                          category,
                          newName: category.name,
                          type: category.type,
                          newIcon: category.icon,
                          newColor: category.color,
                          newMonthlyLimit: (amount == null || amount == 0)
                              ? null
                              : amount,
                        );
                      },
                child: controller.isLoading.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        Dictionary.saveBtn,
                        style: TextStyle(color: Colors.white),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
