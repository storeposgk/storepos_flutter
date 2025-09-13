import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'database_service.dart';
import '../models/product.dart';
import '../models/transaction.dart';

class BackupService {
  static final DatabaseService _db = DatabaseService();

  // Create backup
  static Future<File> createBackup() async {
    try {
      final products = await _db.getAllProducts();
      final transactions = await _db.getAllTransactions();
      
      final backupData = {
        'version': '1.0',
        'created_at': DateTime.now().toIso8601String(),
        'products': products.map((p) => p.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
      };

      final jsonString = jsonEncode(backupData);
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/restaurant_pos_backup_${DateTime.now().millisecondsSinceEpoch}.json');
      
      return await file.writeAsString(jsonString);
    } catch (e) {
      throw Exception('Failed to create backup: $e');
    }
  }

  // Restore from backup
  static Future<void> restoreBackup(File backupFile) async {
    try {
      final jsonString = await backupFile.readAsString();
      final backupData = jsonDecode(jsonString);
      
      if (backupData['version'] != '1.0') {
        throw Exception('Unsupported backup version');
      }

      // Clear existing data (optional - you might want to merge instead)
      // await _clearAllData();

      // Restore products
      final productsData = backupData['products'] as List;
      for (var productData in productsData) {
        final product = Product.fromJson(productData);
        await _db.insertProduct(product);
      }

      // Restore transactions
      final transactionsData = backupData['transactions'] as List;
      for (var transactionData in transactionsData) {
        final transaction = Transaction.fromJson(transactionData);
        await _db.insertTransaction(transaction);
      }
      
    } catch (e) {
      throw Exception('Failed to restore backup: $e');
    }
  }

  // List available backups
  static Future<List<File>> getAvailableBackups() async {
    final directory = await getApplicationDocumentsDirectory();
    final dir = Directory(directory.path);
    
    if (!await dir.exists()) return [];
    
    final files = await dir.list().toList();
    return files
        .whereType<File>()
        .where((file) => file.path.contains('restaurant_pos_backup_') && file.path.endsWith('.json'))
        .toList();
  }
}