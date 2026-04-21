import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/category_controller.dart';
import '../controller/note_controller.dart';
import '../data/models/category_model.dart';
import '../data/models/note_model.dart';

class NoteFormScreen extends StatefulWidget {
  final NoteModel? existingNote;

  const NoteFormScreen({super.key, this.existingNote});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _contentCtrl;
  CategoryModel? _selectedCategory;
  bool _isSaving = false;

  bool get _isEditing => widget.existingNote != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl =
        TextEditingController(text: widget.existingNote?.title ?? '');
    _contentCtrl =
        TextEditingController(text: widget.existingNote?.content ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cats = context.read<CategoryController>().categories;
      if (cats.isEmpty) return;
      setState(() {
        if (_isEditing) {
          _selectedCategory = cats.firstWhere(
                (c) => c.id == widget.existingNote!.categoryId,
            orElse: () => cats.first,
          );
        } else {
          _selectedCategory = cats.first;
        }
      });
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn danh mục')),
      );
      return;
    }
    setState(() => _isSaving = true);

    final noteCtrl = context.read<NoteController>();
    if (_isEditing) {
      await noteCtrl.updateNote(widget.existingNote!.copyWith(
        title: _titleCtrl.text.trim(),
        content: _contentCtrl.text.trim(),
        categoryId: _selectedCategory!.id,
      ));
    } else {
      await noteCtrl.addNote(
        _titleCtrl.text.trim(),
        _contentCtrl.text.trim(),
        _selectedCategory!.id!,
      );
    }

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_isEditing ? 'Đã cập nhật ghi chú' : 'Đã thêm ghi chú')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _delete() async {
    if (!_isEditing) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa ghi chú'),
        content: const Text('Bạn có chắc muốn xóa ghi chú này không?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Xóa')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<NoteController>().deleteNote(widget.existingNote!.id!);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Đã xóa ghi chú')));
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryController>().categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa ghi chú' : 'Tạo ghi chú mới'),
        centerTitle: true,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _isSaving ? null : _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Category dropdown ──
              DropdownButtonFormField<CategoryModel>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Danh mục',
                  prefixIcon: const Icon(Icons.category_outlined),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                items: categories
                    .map((cat) => DropdownMenuItem(
                  value: cat,
                  child: Text(cat.name),
                ))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val),
                validator: (v) => v == null ? 'Vui lòng chọn danh mục' : null,
              ),
              const SizedBox(height: 16),

              // ── Title ──
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Tiêu đề',
                  hintText: 'Nhập tiêu đề...',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                textInputAction: TextInputAction.next,
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tiêu đề' : null,
              ),
              const SizedBox(height: 16),

              // ── Content ──
              TextFormField(
                controller: _contentCtrl,
                decoration: InputDecoration(
                  labelText: 'Nội dung',
                  hintText: 'Nhập nội dung...',
                  prefixIcon: const Icon(Icons.notes),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                maxLines: 7,
                minLines: 4,
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Vui lòng nhập nội dung' : null,
              ),
              const SizedBox(height: 24),

              // ── Save button ──
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    _isSaving
                        ? 'Đang lưu...'
                        : (_isEditing ? 'Cập nhật' : 'Lưu ghi chú'),
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}