import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/currency_input_formatter.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/components/app_bottom_sheet.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/components/progress_card.dart';
import 'package:atur_dompet/core/components/section_tab.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/modules/categories/controllers/category_controller.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class CategoryPage extends GetView<CategoryController> {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.manageCategories),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.incomeCategories.isEmpty &&
            controller.expenseCategories.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }
        return DefaultTabController(
          length: 2,
          child: Builder(
            builder: (context) {
              final tabController = DefaultTabController.of(context);

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    children: [
                      // Tab Selector
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: AnimatedBuilder(
                          animation: tabController.animation!,
                          builder: (context, _) => SectionTab<int>(
                            selectedValue: tabController.animation!.value
                                .round(),
                            onChanged: tabController.animateTo,
                            items: const [
                              SectionTabItem(
                                value: 0,
                                label: Dictionary.expense,
                                icon: Icons.arrow_upward,
                              ),
                              SectionTabItem(
                                value: 1,
                                label: Dictionary.income,
                                icon: Icons.arrow_downward,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Tab Content
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildTab(
                              context,
                              type: TransactionType.expense,
                              title: Dictionary.expenseCategory,
                            ),
                            _buildTab(
                              context,
                              type: TransactionType.income,
                              title: Dictionary.incomeCategory,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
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
          icon: const Icon(Icons.add, color: Colors.white),
          tooltip: Dictionary.addTransaction,
          onPressed: () => _showCategoryDialog(context),
        ),
      ),
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required String type,
    required String title,
  }) {
    return RefreshIndicator(
      color: Colors.black,
      onRefresh: () async {
        await controller.fetchCategories();
        await controller.fetchOverallBudget();
      },
      child: Obx(() {
        final items = type == TransactionType.expense
            ? controller.expenseCategories.toList()
            : controller.incomeCategories.toList();

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(12),
          children: [_buildSection(context, title: title, categories: items)],
        );
      }),
    );
  }

  // Judul + jumlah, lalu grid kartu (2 kolom di tablet)
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<CategoryTransaction> categories,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categories.isEmpty)
          const Center(child: Text(Dictionary.noCategory))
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
                  for (final category in categories)
                    SizedBox(
                      width: width,
                      child: ProgressCard.category(
                        category: category,
                        spent: controller.spentThisMonth(category.id),
                        isExpense: category.type == TransactionType.expense,
                        trailing: _buildMenu(context, category),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildAmount(
    BuildContext context,
    double spent,
    double limit, {
    required bool isOver,
  }) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          text: FormatHelper.currencyFormatter.format(spent),
          style: AppTheme.monoTextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isOver ? Theme.of(context).colorScheme.error : Colors.black,
          ),
          children: [
            TextSpan(
              text: ' / ${FormatHelper.currencyFormatter.format(limit)}',
              style: AppTheme.monoTextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(double ratio, Color color, {double height = 10}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surfaceSunken,
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
          child: ColoredBox(color: color, child: const SizedBox.expand()),
        ),
      ),
    );
  }

  Widget _buildBarLabel(
    BuildContext context,
    String label,
    double ratio,
    Color color,
    bool hasLimit,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
        ),
        Text(
          hasLimit ? '${(ratio * 100).toStringAsFixed(1)}%' : '—',
          style: AppTheme.monoTextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildMenu(BuildContext context, CategoryTransaction category) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.black),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: Colors.black, width: 2),
      ),
      onSelected: (value) {
        if (value == 'edit') {
          _showCategoryDialog(context, category: category);
        } else {
          _confirmDelete(category);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.black, size: 20),
              SizedBox(width: 10),
              Text(Dictionary.editBtn),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red, size: 20),
              SizedBox(width: 10),
              Text(
                Dictionary.deleteBtn,
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // DIALOG Create/Update
  void _showCategoryDialog(
    BuildContext context, {
    CategoryTransaction? category,
    String initialType = TransactionType.expense,
  }) {
    final isEdit = category != null;

    final nameController = TextEditingController(
      text: isEdit ? category.name : '',
    );
    var selectedType = (isEdit ? category.type : initialType).obs;
    var selectedIcon =
        (isEdit && category.icon != null ? category.icon! : 'others').obs;
    var selectedColor =
        (isEdit
                ? CategoryHelper.hexToColor(category.color)
                : CategoryHelper.availableColors.first)
            .obs;
    final limitController = TextEditingController(
      text: (isEdit && category.monthlyLimit != null)
          ? category.monthlyLimit!.toInt().toString()
          : '',
    );

    AppBottomSheet.show(
      context: context,
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEdit ? Dictionary.editCategory : Dictionary.addCategory,
              style: Get.textTheme.headlineSmall,
            ),
            const SizedBox(height: 15),

            // Input Name
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: Dictionary.categoryName,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Tipe (Income / Expense)
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(Dictionary.income),
                ),
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(Dictionary.expense),
                ),
              ],
              selected: {selectedType.value},
              onSelectionChanged: (Set<String> newSelection) {
                selectedType.value = newSelection.first;
              },
            ),
            const SizedBox(height: 15),
            if (selectedType.value == TransactionType.expense) ...[
              TextField(
                controller: limitController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  CurrencyInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: Dictionary.categoryLimit,
                  hintText: Dictionary.categoryLimitHint,
                  prefixIcon: Icon(Icons.pie_chart_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
            ],

            // Icon
            const Text(
              Dictionary.categoryIcon,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: CategoryHelper.availableIcons.keys.map((iconKey) {
                final isSelected = selectedIcon.value == iconKey;
                return InkWell(
                  onTap: () => selectedIcon.value = iconKey,
                  child: CircleAvatar(
                    backgroundColor: isSelected
                        ? Colors.black
                        : Colors.grey.shade200,
                    child: Icon(
                      CategoryHelper.availableIcons[iconKey],
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                );
              }).toList(),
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
            const SizedBox(height: 20),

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
                            selectedIcon.value.isEmpty) {
                          CustomNotification.showError(
                            Dictionary.formIsRequired,
                          );
                          return;
                        }
                        // Convert to hex
                        final hexColor = CategoryHelper.colorToHex(
                          selectedColor.value,
                        );
                        final rawLimit = limitController.text.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final monthlyLimit =
                            selectedType.value == TransactionType.expense &&
                                rawLimit.isNotEmpty
                            ? double.tryParse(rawLimit)
                            : null;

                        if (isEdit) {
                          // EDIT
                          controller.editCategory(
                            category,
                            newName: nameController.text.trim(),
                            type: selectedType.value,
                            newIcon: selectedIcon.value,
                            newColor: hexColor,
                            newMonthlyLimit: monthlyLimit,
                          );
                        } else {
                          // CREATE
                          controller.addCategory(
                            name: nameController.text.trim(),
                            type: selectedType.value,
                            icon: selectedIcon.value,
                            color: hexColor,
                            monthlyLimit: monthlyLimit,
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
  void _confirmDelete(CategoryTransaction category) {
    Get.defaultDialog(
      title: Dictionary.deleteCategory,
      middleText: '${Dictionary.deleteCategoryDialog} - ${category.name}',
      textConfirm: Dictionary.deleteBtn,
      textCancel: Dictionary.cancelBtn,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.removeCategory(category);
      },
    );
  }
}
