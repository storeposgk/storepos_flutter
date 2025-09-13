import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/cart_item.dart';
import '../services/storage_service.dart';

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  final StorageService _storage = StorageService();

  List<Transaction> get transactions => _transactions;
  
  double get totalSales => _transactions.fold(0.0, (sum, transaction) => sum + transaction.total);
  
  int get totalTransactions => _transactions.length;
  
  int get totalItemsSold => _transactions.fold(0, (sum, transaction) => 
      sum + transaction.items.fold(0, (itemSum, item) => itemSum + item.quantity));

  TransactionProvider() {
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    // In a real app, this would load from a database
    notifyListeners();
  }

  Future<String> createTransaction({
    required List<CartItem> items,
    required double subtotal,
    required double tax,
    required double discount,
    required double total,
    required double paid,
    required double change,
    required String paymentMethod,
    required String cashier,
    String customer = 'Walk in Customer',
  }) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      invoiceNumber: _generateInvoiceNumber(),
      date: DateTime.now(),
      items: items,
      subtotal: subtotal,
      tax: tax,
      discount: discount,
      total: total,
      paid: paid,
      change: change,
      paymentMethod: paymentMethod,
      cashier: cashier,
      customer: customer,
    );

    _transactions.insert(0, transaction);
    await _storage.saveTransaction(transaction);
    notifyListeners();
    
    return transaction.invoiceNumber;
  }

  String _generateInvoiceNumber() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString();
    return '168${timestamp.substring(timestamp.length - 7)}';
  }

  List<Transaction> getTransactionsByDateRange(DateTime start, DateTime end) {
    return _transactions.where((transaction) {
      return transaction.date.isAfter(start.subtract(const Duration(days: 1))) &&
             transaction.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  Transaction? getTransactionById(String id) {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }
}