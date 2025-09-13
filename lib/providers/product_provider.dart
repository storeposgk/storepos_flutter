import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<String> _categories = ['All'];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final StorageService _storage = StorageService();

  List<Product> get products => _filteredProducts;
  List<String> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  List<Product> get _filteredProducts {
    List<Product> filtered = _products;

    if (_selectedCategory != 'All') {
      filtered = filtered.where((p) => p.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) =>
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (p.sku?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)).toList();
    }

    return filtered;
  }

  ProductProvider() {
    _initializeProducts();
  }

  void _initializeProducts() {
    // Initialize with sample data matching the UI
    _products = [
      Product(id: '1', name: 'Pepsi', category: 'Drinks', price: 30.00, stock: 10, imageUrl: '🥤'),
      Product(id: '2', name: 'Google Pixel 5a', category: 'phones', price: 200.00, stock: 12, imageUrl: '📱'),
      Product(id: '3', name: 'Broccoli', category: 'Grocery', price: 60.00, stock: 14, imageUrl: '🥦'),
      Product(id: '4', name: 'Coca-Cola', category: 'Drinks', price: 55.00, stock: 26, imageUrl: '🥤'),
      Product(id: '5', name: 'iPhone 14', category: 'phones', price: 300.00, stock: 12, imageUrl: '📱'),
      Product(id: '6', name: 'Royco Cubes', category: 'Candy', price: 23.00, stock: 19, imageUrl: '🧊'),
      Product(id: '7', name: 'Royco Mchuzi Mix', category: 'Grocery', price: 35.00, stock: 8, imageUrl: '🥄'),
      Product(id: '8', name: 'Skittles', category: 'Candy', price: 10.00, stock: 11, imageUrl: '🍬'),
      Product(id: '9', name: 'Hubba Bubba', category: 'Candy', price: 15.00, stock: 20, imageUrl: '🍬'),
      Product(id: '10', name: 'Fanta Orange', category: 'Drinks', price: 24.00, stock: 2, imageUrl: '🧡'),
      Product(id: '11', name: 'Samsung Galaxy S23 Ultra', category: 'phones', price: 600.00, stock: 14, imageUrl: '📱'),
      Product(id: '12', name: 'Butter Toast Bread', category: 'Grocery', price: 40.00, stock: 14, imageUrl: '🍞'),
      Product(id: '13', name: 'Hersheys Chocolate', category: 'Candy', price: 34.00, stock: 10, imageUrl: '🍫'),
      Product(id: '14', name: 'Starburst', category: 'Candy', price: 22.00, stock: 15, imageUrl: '🍬'),
      Product(id: '15', name: 'Golden Prize Canned Tuna', category: 'Grocery', price: 67.00, stock: 14, imageUrl: '🥫'),
      Product(id: '16', name: 'Nike Low Dunks', category: 'Shoes', price: 200.00, stock: 21, imageUrl: '👟'),
      Product(id: '17', name: 'High Heels', category: 'Shoes', price: 40.00, stock: 16, imageUrl: '👠'),
      Product(id: '18', name: 'Yeezy Slides', category: 'Shoes', price: 134.00, stock: 22, imageUrl: '👟'),
      Product(id: '19', name: '500ml Still Water', category: 'Drinks', price: 10.00, stock: 8, imageUrl: '💧'),
      Product(id: '20', name: '500ml Sprite', category: 'Drinks', price: 11.00, stock: 14, imageUrl: '🥤'),
      Product(id: '21', name: '500ml Coke', category: 'Drinks', price: 11.00, stock: 15, imageUrl: '🥤'),
      Product(id: '22', name: 'Double Ply Baby Soft 6s', category: 'Stationary', price: 18.00, stock: 17, imageUrl: '🧻'),
      Product(id: '23', name: 'Olive Oil', category: 'General', price: 28.00, stock: 7, imageUrl: '🫒'),
      Product(id: '24', name: 'Koo Baked Beans', category: 'General', price: 8.00, stock: 11, imageUrl: '🥫'),
      Product(id: '25', name: 'Pencils 3 Pack', category: 'Stationary', price: 12.00, stock: 7, imageUrl: '✏️'),
      Product(id: '26', name: 'Assorted Markers 3s', category: 'Stationary', price: 14.00, stock: 17, imageUrl: '🖊️'),
      Product(id: '27', name: 'A4 Exam Pad - 80p', category: 'Stationary', price: 18.00, stock: 10, imageUrl: '📄'),
      Product(id: '28', name: 'AAA Batteries 6s', category: 'General', price: 32.00, stock: 6, imageUrl: '🔋'),
      Product(id: '29', name: 'Cheese Snaks Strip 5s', category: 'General', price: 18.00, stock: 11, imageUrl: '🧀'),
      Product(id: '30', name: '1KG Rice', category: 'General', price: 16.00, stock: 15, imageUrl: '🍚'),
    ];

    _updateCategories();
    notifyListeners();
  }

  void _updateCategories() {
    Set<String> categorySet = {'All'};
    for (var product in _products) {
      categorySet.add(product.category);
    }
    _categories = categorySet.toList();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void addProduct(Product product) {
    _products.add(product);
    _updateCategories();
    notifyListeners();
  }

  void updateProduct(Product product) {
    int index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      notifyListeners();
    }
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    _updateCategories();
    notifyListeners();
  }

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  void updateStock(String productId, int newStock) {
    int index = _products.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _products[index] = _products[index].copyWith(stock: newStock);
      notifyListeners();
    }
  }
}

