// lib/models/transaction.dart
import 'cart_item.dart';

class Transaction {
  final String id;
  final String invoiceNumber;
  final DateTime date;
  final List<CartItem> items;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;
  final double paid;
  final double change;
  final String paymentMethod;
  final String cashier;
  final String customer;

  Transaction({
    required this.id,
    required this.invoiceNumber,
    required this.date,
    required this.items,
    required this.subtotal,
    this.tax = 0.0,
    this.discount = 0.0,
    required this.total,
    required this.paid,
    required this.change,
    required this.paymentMethod,
    required this.cashier,
    this.customer = 'Walk in Customer',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'date': date.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'discount': discount,
      'total': total,
      'paid': paid,
      'change': change,
      'paymentMethod': paymentMethod,
      'cashier': cashier,
      'customer': customer,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      invoiceNumber: json['invoiceNumber'],
      date: DateTime.parse(json['date']),
      items: (json['items'] as List)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      subtotal: json['subtotal'].toDouble(),
      tax: json['tax']?.toDouble() ?? 0.0,
      discount: json['discount']?.toDouble() ?? 0.0,
      total: json['total'].toDouble(),
      paid: json['paid'].toDouble(),
      change: json['change'].toDouble(),
      paymentMethod: json['paymentMethod'],
      cashier: json['cashier'],
      customer: json['customer'] ?? 'Walk in Customer',
    );
  }
}