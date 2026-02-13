import 'package:flutter/material.dart';
import 'package:frontend/models/product.dart';
import 'product_card.dart';

class ProductList extends StatelessWidget {
  final List<Product> products;
  final bool hasMore;
  final VoidCallback onLoadMore;
  final ValueChanged<Product>? onEdit;
  final ValueChanged<Product>? onDelete;

  const ProductList({
    super.key,
    required this.products,
    required this.hasMore,
    required this.onLoadMore,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: products.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == products.length) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
          }
          final product = products[index];
          return ProductCard(
            product: product,
            onEdit: onEdit == null ? null : () => onEdit!(product),
            onDelete: onDelete == null ? null : () => onDelete!(product),
          );
        },
      ),
    );
  }
}
