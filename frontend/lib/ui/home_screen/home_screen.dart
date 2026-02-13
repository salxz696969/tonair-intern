import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/api/api.dart';
import 'package:frontend/models/category.dart';
import 'package:frontend/models/product.dart';
import 'package:frontend/ui/auth_screen/auth_screen.dart';
import 'dart:async';
import 'category_dropdown.dart';
import 'create_product_category_sheet.dart';
import 'product_list.dart';
import 'product_dialogs.dart';
import 'search_bar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final api = API();
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<Product> _products = [];
  List<Category> _categories = [];
  int? _selectedCategoryId;
  int _page = 1;
  final int _limit = 10;
  bool _loading = false;
  bool _hasMore = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = value.trim();
        _page = 1;
        _products.clear();
      });
      _loadProducts();
    });
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await api.getCategories();
      setState(
        () => _categories = [
          Category(id: 0, name: 'All', description: ""),
          ...cats,
        ],
      );
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<void> _loadProducts() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final products = await api.getProducts(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        categoryId: _selectedCategoryId,
        page: _page,
        limit: _limit,
      );
      setState(() {
        if (_page == 1) {
          _products = products;
        } else {
          _products.addAll(products);
        }
        _hasMore = products.length == _limit;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      throw Exception('Failed to load products: $e');
    }
  }

  void _loadNextPage() {
    if (!_hasMore || _loading) return;
    setState(() => _page++);
    _loadProducts();
  }

  void _onLogout() {
    const storage = FlutterSecureStorage();
    storage.delete(key: 'token');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final ok = await showDeleteProductDialog(context, product);
    if (!ok) return;
    try {
      await api.deleteProduct(product.id);
      setState(() {
        _page = 1;
        _products.clear();
      });
      _loadProducts();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete product: $e')));
    }
  }

  Future<void> _editProduct(Product product) async {
    final updated = await showEditProductDialog(
      context: context,
      api: api,
      product: product,
      categories: _categories,
    );

    if (!updated) return;
    if (!mounted) return;
    setState(() {
      _page = 1;
      _products.clear();
    });
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 132, 200, 255),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            backgroundColor: const Color.fromARGB(255, 255, 255, 255),
            barrierColor: const Color.fromARGB(186, 0, 0, 0),
            builder: (context) {
              return CreateProductCategorySheet(
                onCategoryCreated: _loadCategories,
              );
            },
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Intern Project', style: TextStyle(color: Colors.white)),
            InkWell(
              onTap: _onLogout,
              child: const Icon(
                Icons.logout_outlined,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          SearchBarWidget(
            controller: _searchController,
            onChanged: _onSearchChanged,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CategoryDropdown(
              categories: _categories,
              selectedCategoryId: _selectedCategoryId?.toString(),
              onChanged: (val) {
                setState(() {
                  _selectedCategoryId = val == null ? null : int.tryParse(val);
                  _page = 1;
                  _products.clear();
                });
                _loadProducts();
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading && _products.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ProductList(
                    products: _products,
                    hasMore: _hasMore,
                    onLoadMore: _loadNextPage,
                    onEdit: _editProduct,
                    onDelete: _confirmDeleteProduct,
                  ),
          ),
        ],
      ),
    );
  }
}
