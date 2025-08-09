import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../domain/product.dart';

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  final _searchController = TextEditingController();
  List<Product> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  void _loadProducts() {
    final products = Hive.box<Product>('products').values.toList();
    setState(() {
      _filteredProducts = products;
    });
  }

  void _filterProducts(String query) {
    final products = Hive.box<Product>('products').values.toList();
    setState(() {
      _filteredProducts = products.where((p) => 
        p.name.toLowerCase().contains(query.toLowerCase())
      ).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estoque'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddProductDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar produtos...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _filterProducts('');
                  },
                ),
              ),
              onChanged: _filterProducts,
            ),
          ),
          // Products List
          Expanded(
            child: _filteredProducts.isEmpty 
              ? const Center(child: Text('Nenhum produto encontrado'))
              : ListView.builder(
                  itemCount: _filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = _filteredProducts[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: product.stock < 5 ? Colors.red : Colors.green,
                          child: Text(product.name[0].toUpperCase()),
                        ),
                        title: Text(product.name),
                        subtitle: Text('SKU: ${product.sku} • R\$ ${product.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Estoque: ${product.stock}'),
                                if (product.stock < 5)
                                  Text('BAIXO', style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  )),
                              ],
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton(
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit),
                                      SizedBox(width: 8),
                                      Text('Editar'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'stock',
                                  child: Row(
                                    children: [
                                      Icon(Icons.inventory),
                                      SizedBox(width: 8),
                                      Text('Ajustar Estoque'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Excluir', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                switch (value) {
                                  case 'edit':
                                    _showEditProductDialog(context, product);
                                    break;
                                  case 'stock':
                                    _showStockAdjustmentDialog(context, product);
                                    break;
                                  case 'delete':
                                    _showDeleteConfirmation(context, product);
                                    break;
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final nameController = TextEditingController();
    final skuController = TextEditingController();
    final priceController = TextEditingController();
    final stockController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Produto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nome do Produto'),
            ),
            TextField(
              controller: skuController,
              decoration: const InputDecoration(labelText: 'SKU'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: stockController,
              decoration: const InputDecoration(labelText: 'Quantidade em Estoque'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final sku = skuController.text.trim();
              final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;
              final stock = int.tryParse(stockController.text) ?? 0;
              
              if (name.isNotEmpty && sku.isNotEmpty && price > 0) {
                final product = Product(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  sku: sku,
                  price: price,
                  stock: stock,
                );
                
                Hive.box<Product>('products').put(product.id, product);
                _loadProducts();
                Navigator.pop(context);
              }
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    final nameController = TextEditingController(text: product.name);
    final skuController = TextEditingController(text: product.sku);
    final priceController = TextEditingController(text: product.price.toString());
    final stockController = TextEditingController(text: product.stock.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Produto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nome do Produto'),
            ),
            TextField(
              controller: skuController,
              decoration: const InputDecoration(labelText: 'SKU'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Preço (R\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: stockController,
              decoration: const InputDecoration(labelText: 'Quantidade em Estoque'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final sku = skuController.text.trim();
              final price = double.tryParse(priceController.text.replaceAll(',', '.')) ?? 0;
              final stock = int.tryParse(stockController.text) ?? 0;
              
              if (name.isNotEmpty && sku.isNotEmpty && price > 0) {
                final updatedProduct = product.copyWith(
                  name: name,
                  sku: sku,
                  price: price,
                  stock: stock,
                );
                
                Hive.box<Product>('products').put(product.id, updatedProduct);
                _loadProducts();
                Navigator.pop(context);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  void _showStockAdjustmentDialog(BuildContext context, Product product) {
    final adjustmentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajustar Estoque'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Produto: ${product.name}'),
            Text('Estoque atual: ${product.stock}'),
            const SizedBox(height: 16),
            TextField(
              controller: adjustmentController,
              decoration: const InputDecoration(
                labelText: 'Quantidade (+ para adicionar, - para remover)',
                hintText: 'Ex: +5 ou -3',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final adjustment = int.tryParse(adjustmentController.text) ?? 0;
              final newStock = (product.stock + adjustment).clamp(0, 999999);
              
              final updatedProduct = product.copyWith(stock: newStock);
              Hive.box<Product>('products').put(product.id, updatedProduct);
              _loadProducts();
              Navigator.pop(context);
            },
            child: const Text('Ajustar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: Text('Tem certeza que deseja excluir "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Hive.box<Product>('products').delete(product.id);
              _loadProducts();
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}
