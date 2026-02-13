import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:frontend/api/api.dart';
import 'package:frontend/models/category.dart';
import 'package:frontend/models/product.dart';

Future<bool> showDeleteProductDialog(
  BuildContext context,
  Product product,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete product'),
      content: Text('Delete "${product.name}"?'),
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

  return ok == true;
}

Future<bool> showEditProductDialog({
  required BuildContext context,
  required API api,
  required Product product,
  required List<Category> categories,
}) async {
  final nameController = TextEditingController(text: product.name);
  final priceController = TextEditingController(
    text: product.price.toStringAsFixed(2),
  );
  final descriptionController = TextEditingController(
    text: product.description,
  );
  final formKey = GlobalKey<FormState>();
  String? selectedCategoryId = product.categoryId.isEmpty
      ? null
      : product.categoryId;

  final updated = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          Category? selectedItem;
          if (selectedCategoryId != null && categories.isNotEmpty) {
            selectedItem = categories.firstWhere(
              (c) => c.id.toString() == selectedCategoryId,
              orElse: () => categories.first,
            );
          }

          return AlertDialog(
            title: const Text('Edit product'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a product name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a price';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownSearch<Category>(
                      selectedItem: selectedItem,
                      compareFn: (a, b) => a.id == b.id,
                      items: (filter, infiniteScrollProps) => categories,
                      itemAsString: (c) => c.name,
                      decoratorProps: const DropDownDecoratorProps(
                        decoration: InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      popupProps: PopupProps.menu(
                        fit: FlexFit.loose,
                        constraints: const BoxConstraints(),
                        showSearchBox: true,
                        searchFieldProps: const TextFieldProps(
                          decoration: InputDecoration(
                            hintText: 'Search category',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      onChanged: (c) => setDialogState(() {
                        selectedCategoryId = c?.id.toString();
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  if (selectedCategoryId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a category.'),
                      ),
                    );
                    return;
                  }

                  try {
                    await api.updateProduct(
                      id: product.id,
                      name: nameController.text.trim(),
                      price: priceController.text.trim(),
                      description: descriptionController.text.trim(),
                      categoryId: selectedCategoryId!,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(ctx, true);
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update product: $e')),
                    );
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );

  return updated == true;
}
