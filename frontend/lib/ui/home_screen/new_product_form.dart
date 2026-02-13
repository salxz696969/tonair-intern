import 'dart:io';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:frontend/api/api.dart';
import 'package:frontend/models/category.dart';
import 'package:image_picker/image_picker.dart';

class NewProductForm extends StatefulWidget {
  const NewProductForm({super.key});

  @override
  State<NewProductForm> createState() => _NewProductFormState();
}

class _NewProductFormState extends State<NewProductForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _description = TextEditingController();
  final _api = API();
  final _imagePicker = ImagePicker();

  List<Category> _categories = [];
  String? _selectedCategoryId;
  File? _imageFile;
  bool _submitting = false;
  bool _loadingCategories = false;
  String? _categoriesError;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loadingCategories = true;
      _categoriesError = null;
    });
    try {
      final data = await _api.getCategories();
      if (!mounted) return;
      setState(() {
        _categories = data;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _categoriesError = 'Failed to load categories';
      });
    } finally {
      if (mounted) {
        setState(() => _loadingCategories = false);
      }
    }
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() {
      _imageFile = File(picked.path);
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category.')),
      );
      return;
    }
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a product image.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await _api.createProduct(
        name: _name.text.trim(),
        price: _price.text.trim(),
        description: _description.text.trim(),
        categoryId: _selectedCategoryId!,
        imageFile: _imageFile!,
      );
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to create product: $e')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _name,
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
                      controller: _price,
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
                    _loadingCategories
                        ? const Center(child: CircularProgressIndicator())
                        : DropdownSearch<Category>(
                            selectedItem: _selectedCategoryId == null
                                ? null
                                : _categories.firstWhere(
                                    (c) =>
                                        c.id.toString() == _selectedCategoryId,
                                    orElse: () => _categories.first,
                                  ),
                            compareFn: (a, b) => a.id == b.id,
                            items: (filter, infiniteScrollProps) => _categories,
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
                            onChanged: (c) => setState(() {
                              _selectedCategoryId = c?.id.toString();
                            }),
                          ),
                    if (_categoriesError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _categoriesError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _description,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: _submitting ? null : _pickImage,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue, width: 1.5),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_outlined, color: Colors.blue),
                              const SizedBox(width: 8),
                              Text(
                                _imageFile == null
                                    ? 'Upload image'
                                    : 'Change image',
                                style: TextStyle(color: Colors.blue),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    if (_imageFile != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _imageFile!.path.split(Platform.pathSeparator).last,
                        style: const TextStyle(
                          color: Color.fromARGB(255, 110, 110, 110),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Spacer(),
                    InkWell(
                      onTap: _submitting ? null : _submit,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _submitting
                              ? const Color.fromARGB(255, 160, 160, 160)
                              : Colors.blue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _submitting ? 'Creating...' : 'Create Product',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
