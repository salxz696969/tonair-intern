import 'package:flutter/material.dart';
import 'new_category_form.dart';
import 'new_product_form.dart';

class CreateProductCategorySheet extends StatefulWidget {
  final Future<void> Function()? onCategoryCreated;

  const CreateProductCategorySheet({super.key, this.onCategoryCreated});

  @override
  State<CreateProductCategorySheet> createState() =>
      _CreateProductCategorySheetState();
}

class _CreateProductCategorySheetState
    extends State<CreateProductCategorySheet> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        height: 700,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _tabIndex = 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _tabIndex == 0 ? Colors.blue : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'New Product',
                          style: TextStyle(
                            color: _tabIndex == 0 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _tabIndex = 1),
                      child: Container(
                        decoration: BoxDecoration(
                          color: _tabIndex == 1 ? Colors.blue : null,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'New Category',
                          style: TextStyle(
                            color: _tabIndex == 1 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_tabIndex == 0)
              const Expanded(child: NewProductForm())
            else
              Expanded(
                child: NewCategoryForm(onCreated: widget.onCategoryCreated),
              ),
          ],
        ),
      ),
    );
  }
}
