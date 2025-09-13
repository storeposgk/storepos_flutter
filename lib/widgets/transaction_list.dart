import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import 'receipt_dialog.dart';

class TransactionList extends StatelessWidget {
  final List<Transaction> transactions;

  const TransactionList({Key? key, required this.transactions}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(
        child: Text('No transactions found'),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: const [
                SizedBox(width: 120, child: Text('Invoice', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 150, child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 100, child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 100, child: Text('Paid', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 100, child: Text('Change', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 100, child: Text('Method', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 60, child: Text('Till', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 120, child: Text('Cashier', style: TextStyle(fontWeight: FontWeight.bold))),
                SizedBox(width: 100, child: Text('View', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ),
          // Transactions
          Expanded(
            child: ListView.separated(
              itemCount: transactions.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return _buildTransactionRow(context, transaction);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionRow(BuildContext context, Transaction transaction) {
    return InkWell(
      onTap: () => _showReceiptDialog(context, transaction.invoiceNumber),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: Text(
                transaction.invoiceNumber,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(
              width: 150,
              child: Text(_formatDateTime(transaction.date)),
            ),
            SizedBox(
              width: 100,
              child: Text('SSP${transaction.total.toStringAsFixed(2)}'),
            ),
            SizedBox(
              width: 100,
              child: Text('SSP${transaction.paid.toStringAsFixed(2)}'),
            ),
            SizedBox(
              width: 100,
              child: Text('SSP${transaction.change.toStringAsFixed(2)}'),
            ),
            SizedBox(
              width: 100,
              child: Text(transaction.paymentMethod),
            ),
            const SizedBox(
              width: 60,
              child: Text('1'),
            ),
            SizedBox(
              width: 120,
              child: Text(transaction.cashier),
            ),
            SizedBox(
              width: 100,
              child: IconButton(
                onPressed: () => _showReceiptDialog(context, transaction.invoiceNumber),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.visibility, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, String invoiceNumber) {
    showDialog(
      context: context,
      builder: (context) => ReceiptDialog(invoiceNumber: invoiceNumber),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year} ${_getMonthName(dateTime.month)} ${dateTime.day} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
