import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/expense_controller.dart';
import '../data/models/expense_model.dart';
import '../data/widgets/expense_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  void _showForm(BuildContext context, ExpenseController ctrl,
      {Expense? expense}) {
    final amountCtrl =
    TextEditingController(text: expense?.amount.toStringAsFixed(0) ?? '');
    final noteCtrl =
    TextEditingController(text: expense?.note ?? '');
    final selCat = RxnInt(expense?.categoryId ?? ctrl.categories.firstOrNull?.id);

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                expense == null ? 'Thêm chi tiêu' : 'Sửa chi tiêu',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Số tiền (đ)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note_outlined),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => DropdownButtonFormField<int>(
                value: selCat.value,
                decoration: const InputDecoration(
                  labelText: 'Danh mục',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: ctrl.categories
                    .map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Text(c.name),
                ))
                    .toList(),
                onChanged: (v) => selCat.value = v,
              )),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text);
                    if (amount == null || amount <= 0) {
                      Get.snackbar('Lỗi', 'Vui lòng nhập số tiền hợp lệ',
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }
                    if (selCat.value == null) {
                      Get.snackbar('Lỗi', 'Vui lòng chọn danh mục',
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }
                    if (expense == null) {
                      ctrl.addExpense(amount, noteCtrl.text, selCat.value!);
                    } else {
                      ctrl.updateExpense(
                          expense.id!, amount, noteCtrl.text, selCat.value!);
                    }
                    Get.back();
                  },
                  child: Text(expense == null ? 'Thêm' : 'Cập nhật'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<ExpenseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý chi tiêu  MSSV:6451071029'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        // Tổng tiền
        final total =
        ctrl.expenses.fold<double>(0, (sum, e) => sum + e.amount);

        return Column(
          children: [
            // Header tổng quan
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tổng chi tiêu',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(
                    '${total.toStringAsFixed(0)}đ',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            // Tổng theo category
            if (ctrl.totals.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Theo danh mục',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: ctrl.totals.length,
                  itemBuilder: (_, i) {
                    final t = ctrl.totals[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              t['categoryName'] ?? 'Khác',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${(t['total'] as double).toStringAsFixed(0)}đ',
                              style: const TextStyle(
                                  color: Colors.teal,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],

            // Danh sách chi tiêu
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Danh sách chi tiêu',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ),
            Expanded(
              child: ctrl.expenses.isEmpty
                  ? const Center(
                child: Text('Chưa có chi tiêu nào.',
                    style: TextStyle(color: Colors.grey)),
              )
                  : ListView.builder(
                itemCount: ctrl.expenses.length,
                itemBuilder: (_, i) {
                  final e = ctrl.expenses[i];
                  return ExpenseCard(
                    expense: e,
                    onEdit: () => _showForm(context, ctrl, expense: e),
                    onDelete: () => Get.defaultDialog(
                      title: 'Xác nhận',
                      middleText: 'Xóa chi tiêu này?',
                      textConfirm: 'Xóa',
                      textCancel: 'Hủy',
                      confirmTextColor: Colors.white,
                      buttonColor: Colors.red,
                      onConfirm: () {
                        ctrl.deleteExpense(e.id!);
                        Get.back();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () => _showForm(context, ctrl),
        child: const Icon(Icons.add),
      ),
    );
  }
}