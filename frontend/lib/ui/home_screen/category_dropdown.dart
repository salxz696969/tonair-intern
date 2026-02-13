import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:frontend/models/category.dart';

class CategoryDropdown extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onChanged;
  final ValueChanged<Category>? onEdit;
  final ValueChanged<Category>? onDelete;

  const CategoryDropdown({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onChanged,
    this.onEdit,
    this.onDelete,
  });

  Category? _selectedCategory() {
    if (selectedCategoryId == null) return null;
    for (final c in categories) {
      if (c.id.toString() == selectedCategoryId) return c;
    }
    return null;
  }

  Future<void> _confirmDelete(BuildContext context, Category item) async {
    if (onDelete == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category'),
        content: Text('Delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) onDelete!(item);
  }

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<Category>(
      items: (filter, infiniteScrollProps) => categories,
      selectedItem: _selectedCategory(),
      itemAsString: (c) => c.name,
      compareFn: (a, b) => a.id == b.id,
      onChanged: (c) => onChanged(c?.id.toString()),
      decoratorProps: const DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: 'Category',
          border: OutlineInputBorder(),
        ),
      ),
      popupProps: PopupProps.menu(
        showSearchBox: true,
        itemBuilder: (context, item, isSelected, isFocused) {
          return ListTile(
            selected: isSelected,
            title: Text(item.name),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: onEdit == null ? null : () => onEdit!(item),
                ),
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete, size: 18),
                  onPressed: onDelete == null
                      ? null
                      : () => _confirmDelete(context, item),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
