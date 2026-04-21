import 'package:get/get.dart';
import '../data/models/category_model.dart';
import '../data/models/expense_model.dart';
import '../data/repository/db_repository.dart';

class ExpenseController extends GetxController {
  final _repo = DbRepository();

  final expenses = <Expense>[].obs;
  final categories = <Category>[].obs;
  final totals = <Map<String, dynamic>>[].obs;

  // Form state
  final selectedCategoryId = RxnInt();
  double grandTotal = 0;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    categories.value = await _repo.getCategories();
    expenses.value = await _repo.getExpenses();
    totals.value = await _repo.getTotalByCategory();
    grandTotal = expenses.fold(0, (sum, e) => sum + e.amount);
  }

  Future<void> addExpense(double amount, String note, int categoryId) async {
    final e = Expense(amount: amount, note: note, categoryId: categoryId);
    await _repo.insertExpense(e);
    await loadAll();
  }

  Future<void> updateExpense(
      int id, double amount, String note, int categoryId) async {
    final e = Expense(
        id: id, amount: amount, note: note, categoryId: categoryId);
    await _repo.updateExpense(e);
    await loadAll();
  }

  Future<void> deleteExpense(int id) async {
    await _repo.deleteExpense(id);
    await loadAll();
  }
}