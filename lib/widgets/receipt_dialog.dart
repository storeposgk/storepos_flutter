import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class ReceiptDialog extends StatelessWidget {
  final String invoiceNumber;

  const ReceiptDialog({Key? key, required this.invoiceNumber}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, child) {
        final transaction = provider.transactions.firstWhere(
          (t) => t.invoiceNumber == invoiceNumber,
        );

        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Receipt'),
              ElevatedButton.icon(
                onPressed: () {
                  // Print functionality
                },
                icon: const Icon(Icons.print, size: 16),
                label: const Text('Print'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Business header
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Icon(
                          Icons.visibility,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'De Madyt',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('Juba, Jebel'),
                      const Text('Juba, town'),
                      const Text('Tel: +211982652822'),
                      const Text('Vat No: 20'),
                    ],
                  ),
                ),
                const Divider(),
                
                // Transaction details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Invoice : ${transaction.invoiceNumber}'),
                        Text('Ref No : ${transaction.invoiceNumber}'),
                        Text('Customer : ${transaction.customer}'),
                        Text('Cashier : ${transaction.cashier}'),
                      ],
                    ),
                    Text('Date : ${_formatDateTime(transaction.date)}'),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Items
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Row(
                          children: const [
                            Expanded(child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                            SizedBox(width: 50, child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                            SizedBox(width: 60, child: Text('Price', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                        ),
                        const Divider(),
                        ...transaction.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(child: Text(item.productName)),
                              SizedBox(width: 50, child: Text(item.quantity.toString())),
                              SizedBox(width: 60, child: Text('SSP${item.total.toStringAsFixed(2)}')),
                            ],
                          ),
                        )).toList(),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                
                // Totals
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Subtotal'),
                        Text('SSP${transaction.subtotal.toStringAsFixed(2)}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Discount'),
                        Text('SSP${transaction.discount.toStringAsFixed(2)}'),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('SSP${transaction.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Paid'),
                        Text('SSP${transaction.paid.toStringAsFixed(2)}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Change'),
                        Text('SSP${transaction.change.toStringAsFixed(2)}'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Method'),
                        Text(transaction.paymentMethod),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Transaction Code'),
                        Text('DXG5#3\$0F'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Thank you for shopping with us',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Right-Click and Reload if you get stuck',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day} May 2023 ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
  }
}