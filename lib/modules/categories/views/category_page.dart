import 'package:atur_dompet/config/theme/app_theme.dart';
import 'package:atur_dompet/config/utils/category_helper.dart';
import 'package:atur_dompet/config/utils/currency_input_formatter.dart';
import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/config/utils/format_helper.dart';
import 'package:atur_dompet/core/components/custom_appbar.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/modules/categories/controllers/category_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CategoryPage extends GetView<CategoryController> {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.standard(title: Dictionary.categories),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.incomeCategories.isEmpty &&
            controller.expenseCategories.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.black),
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.fetchCategories(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CREATE BUTTON
                SizedBox(
                  width: .infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    iconAlignment: IconAlignment.end,
                    label: Text(Dictionary.addCategoryBtn),
                    onPressed: () => _showCategoryDialog(context),
                  ),
                ),
                const SizedBox(height: 40),

                // INCOME CATEGORIES
                Text(
                  Dictionary.incomeCategory.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 15),
                _buildCategoryList(
                  context,
                  categories: controller.incomeCategories,
                  hasShadow: true,
                ),
                const SizedBox(height: 40),

                // EXPENSE CATEGORIES
                Text(
                  Dictionary.expenseCategory.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 15),
                _buildCategoryList(
                  context,
                  categories: controller.expenseCategories,
                  hasShadow: false,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // BUILD LIST Category
  Widget _buildCategoryList(
    BuildContext context, {
    required List<CategoryTransaction> categories,
    required bool hasShadow,
  }) {
    if (categories.isEmpty) {
      return const Center(child: Text(Dictionary.noCategory));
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
        children: categories.map((category) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: CategoryHelper.hexToColor(category.color),
                        border: Border.all(color: Colors.black, width: 2),
                      ),
                      child: Icon(
                        CategoryHelper.getIconData(category.icon),
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(child: Text(category.name.toUpperCase())),
                    // POPUP MENU (MORE VERTICAL)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.black),
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                        side: BorderSide(color: Colors.black, width: 2),
                      ),
                      onSelected: (String value) {
                        if (value == 'edit') {
                          _showCategoryDialog(context, category: category);
                        } else if (value == 'delete') {
                          _confirmDelete(category);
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
                if (category.type == TransactionType.expense &&
                    category.hasLimit)
                  _buildLimitProgress(category),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLimitProgress(CategoryTransaction category) {
    final spent = controller.spentThisMonth(category.id);
    final limit = category.monthlyLimit!;
    final ratio = (spent / limit).clamp(0.0, 1.0);
    final isOver = spent > limit;
    final barColor = isOver
        ? AppTheme.error
        : (ratio >= 0.8 ? AppTheme.warning : Colors.black);

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: Colors.grey[300],
              color: barColor,
            ),
          ),
          const SizedBox(height: 3),
          Wrap(
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                '${FormatHelper.currencyFormatter.format(spent)} / ${FormatHelper.currencyFormatter.format(limit)}',
                style: TextStyle(
                  fontSize: 11,
                  color: isOver ? AppTheme.error : Colors.grey[700],
                  fontWeight: isOver ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (isOver)
                Text(
                  Dictionary.limitExceeded,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // DIALOG Create/Update
  void _showCategoryDialog(
    BuildContext context, {
    CategoryTransaction? category,
  }) {
    final isEdit = category != null;

    final nameController = TextEditingController(
      text: isEdit ? category.name : '',
    );
    var selectedType = (isEdit ? category.type : TransactionType.expense).obs;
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

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(
          25,
          25,
          25,
          MediaQuery.of(context).viewInsets.bottom + 25,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
        ),
        child: SingleChildScrollView(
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

                //  Icon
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
                            color: isSelected
                                ? Colors.black
                                : Colors.transparent,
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                    ),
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
                            // Convert to hext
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
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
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
