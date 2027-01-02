import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/config/utils/enum.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/category_transaction.dart';
import 'package:atur_dompet/core/repositories/budget_repository.dart';
import 'package:atur_dompet/core/repositories/category_repository.dart';
import 'package:atur_dompet/modules/transactions/controllers/transaction_controller.dart';
import 'package:get/get.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository = CategoryRepository();
  final BudgetRepository _budgetRepository = BudgetRepository();

  var transferCategories = <CategoryTransaction>[].obs;
  var incomeCategories = <CategoryTransaction>[].obs;
  var expenseCategories = <CategoryTransaction>[].obs;
  var isLoading = false.obs;
  var overallMonthlyBudget = 0.0.obs;
  var isBudgetLoading = false.obs;

  // Tab State (0 = Income, 1 = Expense)
  var selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchOverallBudget();
  }

  Future<void> fetchOverallBudget() async {
    isBudgetLoading.value = true;
    try {
      final budget = await _budgetRepository.getBudgetSetting();
      overallMonthlyBudget.value = budget?.monthlyBudget ?? 0;
    } catch (e) {
      CustomNotification.showError(e.toString());
    } finally {
      isBudgetLoading.value = false;
    }
  }

  Future<bool> setOverallBudget(double amount) async {
    isBudgetLoading.value = true;
    try {
      await _budgetRepository.setMonthlyBudget(amount);
      overallMonthlyBudget.value = amount;
      CustomNotification.showSuccess('Budget bulanan berhasil disimpan');
      return true;
    } catch (e) {
      CustomNotification.showError(e.toString());
      return false;
    } finally {
      isBudgetLoading.value = false;
    }
  }

  double get totalAllocatedToCategories => expenseCategories.fold(
    0.0,
    (sum, category) => sum + (category.monthlyLimit ?? 0),
  );

  // Total pengeluaran bulan ini (semua kategori)
  double get totalSpentThisMonth {
    if (!Get.isRegistered<TransactionController>()) return 0;
    final now = DateTime.now();
    return Get.find<TransactionController>().allTransactions
        .where(
          (trx) =>
              trx.type == TransactionType.expense &&
              trx.transactionDate.year == now.year &&
              trx.transactionDate.month == now.month,
        )
        .fold(0.0, (sum, trx) => sum + trx.amount);
  }

  double spentThisMonth(String categoryId) =>
      spentInMonth(categoryId, DateTime.now());

  double spentInMonth(String categoryId, DateTime month) {
    try {
      final trxC = Get.find<TransactionController>();
      return trxC.allTransactions
          .where(
            (trx) =>
                trx.categoryId == categoryId &&
                trx.type == TransactionType.expense &&
                trx.transactionDate.year == month.year &&
                trx.transactionDate.month == month.month,
          )
          .fold(0.0, (sum, trx) => sum + trx.amount);
    } catch (_) {
      return 0;
    }
  }

  // Fetch Categories
  Future<void> fetchCategories() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repository.getCategories(TransactionType.income),
        _repository.getCategories(TransactionType.expense),
        _repository.getCategories(TransactionType.transfer),
      ]);

      incomeCategories.assignAll(results[0]);
      expenseCategories.assignAll(results[1]);
      transferCategories.assignAll(results[2]);
    } catch (e) {
      CustomNotification.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // Add Category
  Future<void> addCategory({
    required String name,
    required String type,
    String? icon,
    String? color,
    double? monthlyLimit,
  }) async {
    if (name.trim().isEmpty) {
      CustomNotification.showError(Dictionary.formIsRequired);
      return;
    }

    try {
      isLoading.value = true;

      await _repository.createCategory(
        name: name.trim(),
        type: type,
        icon: icon,
        color: color,
        monthlyLimit: type == TransactionType.expense ? monthlyLimit : null,
      );

      await fetchCategories();
      Get.back();

      CustomNotification.showSuccess(Dictionary.succAddCategory);
    } catch (e) {
      CustomNotification.showError(Dictionary.failAddCategory);
    } finally {
      isLoading.value = false;
    }
  }

  // Update Category
  Future<bool> editCategory(
    CategoryTransaction category, {
    required String newName,
    required String type,
    String? newIcon,
    String? newColor,
    double? newMonthlyLimit,
  }) async {
    isLoading.value = true;
    try {
      await _repository.updateCategory(
        categoryId: category.id,
        name: newName,
        type: type,
        icon: newIcon,
        color: newColor,
        monthlyLimit: type == TransactionType.expense ? newMonthlyLimit : null,
      );

      await fetchCategories();
      Get.back();

      CustomNotification.showSuccess(Dictionary.succUpdateCategory);
      return true;
    } catch (e) {
      CustomNotification.showError(Dictionary.failUpdateCategory);

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Delete Category
  Future<bool> removeCategory(CategoryTransaction category) async {
    isLoading.value = true;
    try {
      await _repository.deleteCategory(category.id);

      await fetchCategories();

      CustomNotification.showSuccess(Dictionary.succDelCategory);
      return true;
    } catch (e) {
      CustomNotification.showError(Dictionary.failDelCategory);

      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
