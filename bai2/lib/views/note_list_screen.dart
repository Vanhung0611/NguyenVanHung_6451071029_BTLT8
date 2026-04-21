import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/category_controller.dart';
import '../controller/note_controller.dart';
import '../data/models/category_model.dart';
import '../data/models/note_model.dart';
import 'category_screen.dart';
import 'note_form_screen.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<CategoryController>().loadCategories();
      await context.read<NoteController>().loadNotes();
    });
  }

  Future<void> _goToForm({NoteModel? note}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(existingNote: note)),
    );
    if (mounted) {
      final noteCtrl = context.read<NoteController>();
      await noteCtrl.loadNotes(categoryId: noteCtrl.selectedCategoryId);
    }
  }

  Future<void> _goToCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoryScreen()),
    );
    if (mounted) {
      await context.read<CategoryController>().loadCategories();
      final noteCtrl = context.read<NoteController>();
      await noteCtrl.loadNotes(categoryId: noteCtrl.selectedCategoryId);
    }
  }

  Future<void> _confirmDelete(NoteModel note) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa ghi chú'),
        content: Text('Xóa "${note.title}"?'),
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
      await context.read<NoteController>().deleteNote(note.id!);
    }
  }

  static const _palette = [
    Color(0xFF4F7EFF),
    Color(0xFF22C55E),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
  ];

  Color _colorFor(int? id) => _palette[(id ?? 0) % _palette.length];

  @override
  Widget build(BuildContext context) {
    // Watch both controllers HERE (parent context) and pass data down.
    // This prevents "Provider not found" in child widgets.
    final categories = context.watch<CategoryController>().categories;
    final noteCtrl = context.watch<NoteController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghi Chú  MSSV:6451071029'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.category_outlined),
            tooltip: 'Quản lý danh mục',
            onPressed: _goToCategories,
          ),
        ],
      ),
      body: Column(
        children: [
          // Pass data directly — _FilterBar does NOT call Provider internally
          _FilterBar(
            categories: categories,
            activeId: noteCtrl.selectedCategoryId,
            onFilter: (id) =>
                context.read<NoteController>().filterByCategory(id),
          ),

          // Expanded fills remaining bounded space inside Scaffold.body
          Expanded(
            child: noteCtrl.isLoading
                ? const Center(child: CircularProgressIndicator())
                : noteCtrl.notes.isEmpty
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.note_alt_outlined,
                      size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'Không có ghi chú nào',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 16),
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              itemCount: noteCtrl.notes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (_, i) {
                final note = noteCtrl.notes[i];
                final catColor = _colorFor(note.categoryId);
                return Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    title: Text(
                      note.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          note.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: catColor.withOpacity(0.15),
                            borderRadius:
                            BorderRadius.circular(20),
                            border: Border.all(
                                color:
                                catColor.withOpacity(0.4)),
                          ),
                          child: Text(
                            note.categoryName ?? '',
                            style: TextStyle(
                                fontSize: 11,
                                color: catColor,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      onPressed: () => _confirmDelete(note),
                    ),
                    onTap: () => _goToForm(note: note),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToForm,
        tooltip: 'Thêm ghi chú',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ── Stateless: receives data as params, NEVER calls Provider internally ──────
class _FilterBar extends StatelessWidget {
  final List<CategoryModel> categories;
  final int? activeId;
  final void Function(int? categoryId) onFilter;

  const _FilterBar({
    required this.categories,
    required this.activeId,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tất cả'),
              selected: activeId == null,
              onSelected: (_) => onFilter(null),
            ),
          ),
          ...categories.map(
                (cat) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat.name),
                selected: activeId == cat.id,
                onSelected: (_) => onFilter(cat.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}