import 'dart:io';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../models/transaction.dart';
import '../models/product.dart';

class ExportService {
  // Export transactions to CSV
  static Future<File> exportTransactionsToCSV(List<Transaction> transactions) async {
    List<List<dynamic>> rows = [];
    
    // Header row
    rows.add([
      'Invoice Number',
      'Date',
      'Customer',
      'Cashier',
      'Items Count',
      'Subtotal',
      'Tax',
      'Discount',
      'Total',
      'Paid',
      'Change',
      'Payment Method',
    ]);

    // Data rows
    for (Transaction transaction in transactions) {
      rows.add([
        transaction.invoiceNumber,
        transaction.date.toIso8601String(),
        transaction.customer,
        transaction.cashier,
        transaction.items.length,
        transaction.subtotal,
        transaction.tax,
        transaction.discount,
        transaction.total,
        transaction.paid,
        transaction.change,
        transaction.paymentMethod,
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    
    return await file.writeAsString(csv);
  }

  // Export products to CSV
  static Future<File> exportProductsToCSV(List<Product> products) async {
    List<List<dynamic>> rows = [];
    
    // Header row
    rows.add([
      'ID',
      'Name',
      'Category',
      'Price',
      'Stock',
      'SKU',
    ]);

    // Data rows
    for (Product product in products) {
      rows.add([
        product.id,
        product.name,
        product.category,
        product.price,
        product.stock,
        product.sku ?? '',
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/products_${DateTime.now().millisecondsSinceEpoch}.csv');
    
    return await file.writeAsString(csv);
  }

  // Generate receipt PDF
  static Future<void> generateReceiptPDF(Transaction transaction) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Container(
                      width: 60,
                      height: 60,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.orange,
                        borderRadius: pw.BorderRadius.circular(30),
                      ),
                      child: pw.Center(
                        child: pw.Icon(
                          pw.IconData(0xe8f4), // visibility icon
                          color: PdfColors.white,
                          size: 30,
                        ),
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'De Madyt',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Juba, Jebel'),
                    pw.Text('Juba, town'),
                    pw.Text('Tel: +211982652822'),
                    pw.Text('Vat No: 20'),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              
              // Transaction details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Invoice: ${transaction.invoiceNumber}'),
                      pw.Text('Ref No: ${transaction.invoiceNumber}'),
                      pw.Text('Customer: ${transaction.customer}'),
                      pw.Text('Cashier: ${transaction.cashier}'),
                    ],
                  ),
                  pw.Text('Date: ${_formatDate(transaction.date)}'),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Items table
              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  // Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Items
                  ...transaction.items.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item.productName),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item.quantity.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('SSP${item.total.toStringAsFixed(2)}'),
                      ),
                    ],
                  )).toList(),
                ],
              ),
              pw.SizedBox(height: 20),
              
              // Totals
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Subtotal:'),
                      pw.Text('SSP${transaction.subtotal.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Discount:'),
                      pw.Text('SSP${transaction.discount.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Total:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text('SSP${transaction.total.toStringAsFixed(2)}', 
                              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Paid:'),
                      pw.Text('SSP${transaction.paid.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Change:'),
                      pw.Text('SSP${transaction.change.toStringAsFixed(2)}'),
                    ],
                  ),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Method:'),
                      pw.Text(transaction.paymentMethod),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Center(
                child: pw.Text(
                  'Thank you for shopping with us',
                  style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
                ),
              ),
            ],
          );
        },
      ),
    );

    // Print or save the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // Generate sales report PDF
  static Future<void> generateSalesReportPDF(
    List<Transaction> transactions,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final pdf = pw.Document();

    double totalSales = transactions.fold(0.0, (sum, t) => sum + t.total);
    int totalTransactions = transactions.length;
    double averageTransaction = totalTransactions > 0 ? totalSales / totalTransactions : 0.0;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Text(
                  'Sales Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  '${_formatDate(startDate)} - ${_formatDate(endDate)}',
                  style: const pw.TextStyle(fontSize: 16),
                ),
              ),
              pw.SizedBox(height: 30),
              
              // Summary statistics
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('Total Sales', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('SSP${totalSales.toStringAsFixed(2)}'),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text('Transactions', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text(totalTransactions.toString()),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text('Average Sale', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Text('SSP${averageTransaction.toStringAsFixed(2)}'),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),
              
              // Transactions table
              pw.Text('Transactions', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table(
                border: pw.TableBorder.all(),
                columnWidths: {
                  0: const pw.FlexColumnWidth(2),
                  1: const pw.FlexColumnWidth(2),
                  2: const pw.FlexColumnWidth(1),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1),
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Invoice', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Items', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('Method', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    ],
                  ),
                  // Transactions
                  ...transactions.take(20).map((transaction) => pw.TableRow(
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.invoiceNumber)),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(_formatDate(transaction.date))),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.items.length.toString())),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text('SSP${transaction.total.toStringAsFixed(2)}')),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.paymentMethod)),
                    ],
                  )).toList(),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
