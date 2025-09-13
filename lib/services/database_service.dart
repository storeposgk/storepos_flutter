// services/database_service.dart
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';
import '../models/transaction.dart';
import '../models/cart_item.dart';

class DatabaseService {
  static Database? _database;
  static const String _databaseName = 'restaurant_pos.db';
  static const int _databaseVersion = 1;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Products table
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        imageUrl TEXT,
        sku TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        invoiceNumber TEXT NOT NULL UNIQUE,
        date TEXT NOT NULL,
        subtotal REAL NOT NULL,
        tax REAL NOT NULL DEFAULT 0.0,
        discount REAL NOT NULL DEFAULT 0.0,
        total REAL NOT NULL,
        paid REAL NOT NULL,
        change_amount REAL NOT NULL,
        paymentMethod TEXT NOT NULL,
        cashier TEXT NOT NULL,
        customer TEXT NOT NULL DEFAULT 'Walk in Customer',
        created_at TEXT NOT NULL
      )
    ''');

    // Transaction items table
    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        total REAL NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');

    // Insert default categories
    final defaultCategories = ['General', 'Drinks', 'Grocery', 'Candy', 'phones', 'Shoes', 'Stationary'];
    for (String category in defaultCategories) {
      await db.insert('categories', {
        'name': category,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  // Product operations
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', {
      ...product.toJson(),
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) => Product.fromJson(maps[i]));
  }

  Future<Product?> getProduct(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Product.fromJson(maps.first);
    }
    return null;
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      {
        ...product.toJson(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(String id) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateProductStock(String productId, int newStock) async {
    final db = await database;
    return await db.update(
      'products',
      {
        'stock': newStock,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  // Transaction operations
  Future<String> insertTransaction(Transaction transaction) async {
    final db = await database;
    
    await db.transaction((txn) async {
      // Insert transaction
      await txn.insert('transactions', {
        'id': transaction.id,
        'invoiceNumber': transaction.invoiceNumber,
        'date': transaction.date.toIso8601String(),
        'subtotal': transaction.subtotal,
        'tax': transaction.tax,
        'discount': transaction.discount,
        'total': transaction.total,
        'paid': transaction.paid,
        'change_amount': transaction.change,
        'paymentMethod': transaction.paymentMethod,
        'cashier': transaction.cashier,
        'customer': transaction.customer,
        'created_at': DateTime.now().toIso8601String(),
      });

      // Insert transaction items
      for (CartItem item in transaction.items) {
        await txn.insert('transaction_items', {
          'transaction_id': transaction.id,
          'product_id': item.productId,
          'product_name': item.productName,
          'price': item.price,
          'quantity': item.quantity,
          'total': item.total,
        });

        // Update product stock
        final product = await getProduct(item.productId);
        if (product != null) {
          await updateProductStock(item.productId, product.stock - item.quantity);
        }
      }
    });
    
    return transaction.invoiceNumber;
  }

  Future<List<Transaction>> getAllTransactions() async {
    final db = await database;
    final List<Map<String, dynamic>> transactionMaps = await db.query(
      'transactions',
      orderBy: 'created_at DESC',
    );

    List<Transaction> transactions = [];
    for (Map<String, dynamic> transactionMap in transactionMaps) {
      // Get transaction items
      final List<Map<String, dynamic>> itemMaps = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [transactionMap['id']],
      );

      List<CartItem> items = itemMaps.map((itemMap) => CartItem(
        productId: itemMap['product_id'],
        productName: itemMap['product_name'],
        price: itemMap['price'],
        quantity: itemMap['quantity'],
      )).toList();

      transactions.add(Transaction(
        id: transactionMap['id'],
        invoiceNumber: transactionMap['invoiceNumber'],
        date: DateTime.parse(transactionMap['date']),
        items: items,
        subtotal: transactionMap['subtotal'],
        tax: transactionMap['tax'],
        discount: transactionMap['discount'],
        total: transactionMap['total'],
        paid: transactionMap['paid'],
        change: transactionMap['change_amount'],
        paymentMethod: transactionMap['paymentMethod'],
        cashier: transactionMap['cashier'],
        customer: transactionMap['customer'],
      ));
    }

    return transactions;
  }

  Future<Transaction?> getTransactionByInvoice(String invoiceNumber) async {
    final db = await database;
    final List<Map<String, dynamic>> transactionMaps = await db.query(
      'transactions',
      where: 'invoiceNumber = ?',
      whereArgs: [invoiceNumber],
    );

    if (transactionMaps.isEmpty) return null;

    final transactionMap = transactionMaps.first;
    
    // Get transaction items
    final List<Map<String, dynamic>> itemMaps = await db.query(
      'transaction_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionMap['id']],
    );

    List<CartItem> items = itemMaps.map((itemMap) => CartItem(
      productId: itemMap['product_id'],
      productName: itemMap['product_name'],
      price: itemMap['price'],
      quantity: itemMap['quantity'],
    )).toList();

    return Transaction(
      id: transactionMap['id'],
      invoiceNumber: transactionMap['invoiceNumber'],
      date: DateTime.parse(transactionMap['date']),
      items: items,
      subtotal: transactionMap['subtotal'],
      tax: transactionMap['tax'],
      discount: transactionMap['discount'],
      total: transactionMap['total'],
      paid: transactionMap['paid'],
      change: transactionMap['change_amount'],
      paymentMethod: transactionMap['paymentMethod'],
      cashier: transactionMap['cashier'],
      customer: transactionMap['customer'],
    );
  }

  // Category operations
  Future<List<String>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return maps.map((map) => map['name'] as String).toList();
  }

  Future<int> insertCategory(String categoryName) async {
    final db = await database;
    return await db.insert('categories', {
      'name': categoryName,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Analytics
  Future<Map<String, dynamic>> getSalesAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (startDate != null && endDate != null) {
      whereClause = 'WHERE date BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    // Total sales
    final totalSalesResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as transaction_count,
        SUM(total) as total_sales,
        SUM(paid) as total_paid,
        AVG(total) as average_sale
      FROM transactions 
      $whereClause
    ''', whereArgs);

    // Top selling products
    final topProductsResult = await db.rawQuery('''
      SELECT 
        ti.product_name,
        SUM(ti.quantity) as total_quantity,
        SUM(ti.total) as total_sales
      FROM transaction_items ti
      JOIN transactions t ON ti.transaction_id = t.id
      $whereClause
      GROUP BY ti.product_id, ti.product_name
      ORDER BY total_quantity DESC
      LIMIT 10
    ''', whereArgs);

    return {
      'totalSales': totalSalesResult.first['total_sales'] ?? 0.0,
      'transactionCount': totalSalesResult.first['transaction_count'] ?? 0,
      'averageSale': totalSalesResult.first['average_sale'] ?? 0.0,
      'topProducts': topProductsResult,
    };
  }

  // Backup and restore
  Future<String> getDatabasePath() async {
    final db = await database;
    return db.path;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}