import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../inventory/domain/product.dart';
import '../domain/sale.dart';
import '../domain/cart_item.dart';
import '../../clients/domain/client.dart';

// Import providers from main.dart
final cartProvider = StateProvider<List<CartItem>>((ref) => []);
final selectedClientProvider = StateProvider<Client?>((ref) => null);

class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});

  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends ConsumerState<SalesPage> {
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
    final cart = ref.watch(cartProvider);
    final selectedClient = ref.watch(selectedClientProvider);
    
    final subtotal = cart.fold(0.0, (sum, item) => sum + item.total);
    final total = subtotal;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDV - Vendas'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => _showSalesHistory(context),
          ),
        ],
      ),
      body: Row(
        children: [
          // Left side - Products
          Expanded(
            flex: 2,
            child: Column(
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
                    ),
                    onChanged: _filterProducts,
                  ),
                ),
                // Products Grid
                Expanded(
                  child: _filteredProducts.isEmpty 
                    ? const Center(child: Text('Nenhum produto encontrado'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 1.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = _filteredProducts[index];
                          return Card(
                            child: InkWell(
                              onTap: () => _addToCart(product),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: product.stock < 5 ? Colors.red : Colors.green,
                                      child: Text(product.name[0].toUpperCase()),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      product.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'R\$ ${product.price.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Estoque: ${product.stock}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                ),
              ],
            ),
          ),
          // Right side - Cart
          Expanded(
            flex: 1,
            child: Container(
              color: Theme.of(context).colorScheme.surface,
              child: Column(
                children: [
                  // Client Selection
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedClient?.name ?? 'Cliente não selecionado',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.person_add),
                          onPressed: () => _showAddClientDialog(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Cart Items
                  Expanded(
                    child: cart.isEmpty 
                      ? const Center(child: Text('Carrinho vazio'))
                      : ListView.builder(
                          itemCount: cart.length,
                          itemBuilder: (context, index) {
                            final item = cart[index];
                            return ListTile(
                              title: Text(item.name),
                              subtitle: Text('R\$ ${item.unitPrice.toStringAsFixed(2)}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () => _updateQuantity(index, item.quantity - 1),
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () => _updateQuantity(index, item.quantity + 1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _removeFromCart(index),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                  ),
                  // Totals and Checkout
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal:', style: TextStyle(fontSize: 18)),
                            Text('R\$ ${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('R\$ ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: cart.isEmpty ? null : () => _showCheckoutDialog(context),
                            child: const Text('Finalizar Venda'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(Product product) {
    final cart = ref.read(cartProvider);
    final existingIndex = cart.indexWhere((item) => item.productId == product.id);
    
    if (existingIndex >= 0) {
      // Update quantity
      final updatedCart = List<CartItem>.from(cart);
      updatedCart[existingIndex] = CartItem(
        productId: product.id,
        name: product.name,
        unitPrice: product.price,
        quantity: updatedCart[existingIndex].quantity + 1,
      );
      ref.read(cartProvider.notifier).state = updatedCart;
    } else {
      // Add new item
      final newCart = List<CartItem>.from(cart);
      newCart.add(CartItem(
        productId: product.id,
        name: product.name,
        unitPrice: product.price,
        quantity: 1,
      ));
      ref.read(cartProvider.notifier).state = newCart;
    }
  }

  void _updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _removeFromCart(index);
      return;
    }
    
    final cart = ref.read(cartProvider);
    final updatedCart = List<CartItem>.from(cart);
    updatedCart[index] = CartItem(
      productId: updatedCart[index].productId,
      name: updatedCart[index].name,
      unitPrice: updatedCart[index].unitPrice,
      quantity: newQuantity,
    );
    ref.read(cartProvider.notifier).state = updatedCart;
  }

  void _removeFromCart(int index) {
    final cart = ref.read(cartProvider);
    final updatedCart = List<CartItem>.from(cart);
    updatedCart.removeAt(index);
    ref.read(cartProvider.notifier).state = updatedCart;
  }

  void _showCheckoutDialog(BuildContext context) {
    final discountController = TextEditingController();
    String selectedPaymentMethod = 'PIX';
    final receivedAmountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalizar Venda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: discountController,
              decoration: const InputDecoration(labelText: 'Desconto (R\$)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedPaymentMethod,
              decoration: const InputDecoration(labelText: 'Forma de Pagamento'),
              items: ['PIX', 'Dinheiro', 'Cartão'].map((method) => 
                DropdownMenuItem(value: method, child: Text(method))
              ).toList(),
              onChanged: (value) => selectedPaymentMethod = value!,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: receivedAmountController,
              decoration: const InputDecoration(labelText: 'Valor Recebido (R\$)'),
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
              final discount = double.tryParse(discountController.text) ?? 0;
              final receivedAmount = double.tryParse(receivedAmountController.text) ?? 0;
              _processSale(discount, selectedPaymentMethod, receivedAmount);
              Navigator.pop(context);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _processSale(double discount, String paymentMethod, double receivedAmount) {
    final cart = ref.read(cartProvider);
    final selectedClient = ref.read(selectedClientProvider);
    
    if (cart.isEmpty) return;
    
    final subtotal = cart.fold(0.0, (sum, item) => sum + item.total);
    final total = subtotal - discount;
    
    // Create sale
    final sale = Sale(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      items: List.from(cart),
      discount: discount,
      paid: receivedAmount,
    );
    
    // Save sale
    Hive.box<Sale>('sales').put(sale.id, sale);
    
    // Update stock
    for (final item in cart) {
      final product = Hive.box<Product>('products').get(item.productId);
      if (product != null) {
        final updatedProduct = product.copyWith(stock: product.stock - item.quantity);
        Hive.box<Product>('products').put(product.id, updatedProduct);
      }
    }
    
    // Clear cart
    ref.read(cartProvider.notifier).state = [];
    
    // Show receipt
    _showReceipt(sale, paymentMethod, receivedAmount);
  }

  void _showReceipt(Sale sale, String paymentMethod, double receivedAmount) {
    final change = receivedAmount - sale.total;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recibo de Venda'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Venda #${sale.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ...sale.items.map((item) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(item.name)),
                  Text('${item.quantity}x R\$ ${item.unitPrice.toStringAsFixed(2)}'),
                  Text('R\$ ${item.total.toStringAsFixed(2)}'),
                ],
              )),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal:'),
                  Text('R\$ ${sale.subtotal.toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Desconto:'),
                  Text('-R\$ ${sale.discount.toStringAsFixed(2)}'),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('R\$ ${sale.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Forma de Pagamento:'),
                  Text(paymentMethod),
                ],
              ),
              if (paymentMethod == 'Dinheiro') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Valor Recebido:'),
                    Text('R\$ ${receivedAmount.toStringAsFixed(2)}'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Troco:'),
                    Text('R\$ ${change.toStringAsFixed(2)}'),
                  ],
                ),
              ],
              if (paymentMethod == 'PIX') ...[
                const SizedBox(height: 16),
                const Text('QR Code PIX:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                QrImageView(
                  data: _generatePixPayload(sale.total),
                  version: QrVersions.auto,
                  size: 200.0,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  String _generatePixPayload(double amount) {
    // Simplified PIX payload generation
    return '00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426614174000520400005303986540599.905802BR5913LinkVendas Express6008Brasilia62070503***6304';
  }

  void _showAddClientDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Cliente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nome'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Telefone'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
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
              if (name.isNotEmpty) {
                final client = Client(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  phone: phoneController.text.trim(),
                  email: emailController.text.trim(),
                );
                
                Hive.box<Client>('clients').put(client.id, client);
                ref.read(selectedClientProvider.notifier).state = client;
                Navigator.pop(context);
              }
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  void _showSalesHistory(BuildContext context) {
    final sales = Hive.box<Sale>('sales').values.toList();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Histórico de Vendas'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: sales.isEmpty 
            ? const Center(child: Text('Nenhuma venda registrada'))
            : ListView.builder(
                itemCount: sales.length,
                itemBuilder: (context, index) {
                  final sale = sales[index];
                  return ListTile(
                    leading: const Icon(Icons.receipt),
                    title: Text('Venda #${sale.id.substring(0, 8)}'),
                    subtitle: Text('${sale.items.length} itens • ${sale.createdAt.toString().substring(0, 16)}'),
                    trailing: Text('R\$ ${sale.total.toStringAsFixed(2)}'),
                  );
                },
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
