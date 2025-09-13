import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../models/product.dart';

class EditProductDialog extends StatefulWidget {
  final Product product;

  const EditProductDialog({Key? key, required this.product}) : super(key: key);

  @override
  State<EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<EditProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _skuController;
  late String _selectedCategory;
  late String _selectedEmoji;

  final List<String> _categories = [
    'General', 'Drinks', 'Grocery', 'Candy', 'phones', 'Shoes', 'Stationary'
  ];

  final List<String> _emojis = [
    '📦', '🥤', '🍞', '🍬', '📱', '👟', '📄', '🥫', '🧊', '🍫', 
    '🥦', '🧡', '💧', '🧻', '🫒', '🔋', '🧀', '🍚', '✏️', '🖊️'
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _stockController = TextEditingController(text: widget.product.stock.toString());
    _skuController = TextEditingController(text: widget.product.sku ?? '');
    _selectedCategory = widget.product.category;
    _selectedEmoji = widget.product.imageUrl ?? '📦';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Product'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Product Image/Emoji
                Row(
                  children: [
                    const Text('Icon: '),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _selectedEmoji,
                      items: _emojis.map((emoji) => DropdownMenuItem(
                        value: emoji,
                        child: Text(emoji, style: const TextStyle(fontSize: 24)),
                      )).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedEmoji = value!;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Product Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter product name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Category
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Price and Stock
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Price (SSP)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter price';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter valid price';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock Quantity',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter stock';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter valid quantity';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // SKU (optional)
                TextFormField(
                  controller: _skuController,
                  decoration: const InputDecoration(
                    labelText: 'SKU (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updateProduct,
          child: const Text('Update Product'),
        ),
      ],
    );
  }

  void _updateProduct() {
    if (_formKey.currentState!.validate()) {
      final updatedProduct = widget.product.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        price: double.parse(_priceController.text),
        stock: int.parse(_stockController.text),
        imageUrl: _selectedEmoji,
        sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
      );

      context.read<ProductProvider>().updateProduct(updatedProduct);
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${updatedProduct.name} updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
