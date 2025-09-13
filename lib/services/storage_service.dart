import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../models/product.dart';

class StorageService {
  // In a production app, this would use SQLite, Firebase, or another database
  // For now, we'll use in-memory storage
  
  static final List<Transaction> _transactions = [];
  static final List<Product> _products = [];

  Future<void> saveTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    if (kDebugMode) {
      print('Transaction saved: ${transaction.invoiceNumber}');
    }
  }

  Future<List<Transaction>> getTransactions() async {
    return List.from(_transactions);
  }

  Future<void> saveProduct(Product product) async {
    _products.add(product);
    if (kDebugMode) {
      print('Product saved: ${product.name}');
    }
  }

  Future<List<Product>> getProducts() async {
    return List.from(_products);
  }

  Future<void> exportTransactionsToCSV() async {
    // Implementation for CSV export
    if (kDebugMode) {
      print('Exporting transactions to CSV...');
    }
  }

  Future<void> exportTransactionsToPDF() async {
    // Implementation for PDF export
    if (kDebugMode) {
      print('Exporting transactions to PDF...');
    }
  }
}