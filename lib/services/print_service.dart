import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/transaction.dart';

class PrintService {
  static Future<void> printReceipt(Transaction transaction) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(80 * PdfPageFormat.mm, double.infinity),
        margin: const pw.EdgeInsets.all(5 * PdfPageFormat.mm),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Business header
              pw.Container(
                alignment: pw.Alignment.center,
                child: pw.Column(
                  children: [
                    pw.Text(
                      'De Madyt',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text('Juba, Jebel'),
                    pw.Text('Juba, town'),
                    pw.Text('Tel: +211982652822'),
                    pw.Text('Vat No: 20'),
                    pw.SizedBox(height: 10),
                    pw.Text('=' * 32),
                  ],
                ),
              ),
              
              // Transaction info
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Invoice: ${transaction.invoiceNumber}'),
                  pw.Text(_formatDateTime(transaction.date)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Customer: ${transaction.customer}'),
                  pw.Text('Cashier: ${transaction.cashier}'),
                ],
              ),
              pw.Text('=' * 32),
              
              // Items
              pw.SizedBox(height: 10),
              ...transaction.items.map((item) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 2,
                    child: pw.Text(item.productName, style: const pw.TextStyle(fontSize: 10)),
                  ),
                  pw.Text('${item.quantity}x', style: const pw.TextStyle(fontSize: 10)),
                  pw.Text('SSP${item.total.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 10)),
                ],
              )),
              
              pw.Text('-' * 32),
              
              // Totals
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
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Tax:'),
                  pw.Text('SSP${transaction.tax.toStringAsFixed(2)}'),
                ],
              ),
              pw.Text('=' * 32),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('SSP${transaction.total.toStringAsFixed(2)}', 
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ],
              ),
              
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Paid (${transaction.paymentMethod}):'),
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
              
              pw.SizedBox(height: 20),
              pw.Text(
                'Thank you for shopping with us!',
                style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
              ),
              pw.SizedBox(height: 10),
              pw.Text('Transaction Code: DXG5#3\$0F', style: const pw.TextStyle(fontSize: 8)),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Receipt_${transaction.invoiceNumber}',
    );
  }

  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
