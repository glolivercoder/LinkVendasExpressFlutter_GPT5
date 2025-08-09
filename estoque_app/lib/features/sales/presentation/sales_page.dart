import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../inventory/domain/product.dart';
import '../domain/sale.dart';
import '../domain/cart_item.dart';
import '../../clients/domain/client.dart';

// Providers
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
  bool _showDescription = true;
  String _selectedCategory = 'TODOS';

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
        p.name.toLowerCase().contains(query.toLowerCase()) ||
        p.sku.toLowerCase().contains(query.toLowerCase())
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
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header escuro (como na primeira screenshot)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF2C3E50),
            ),
            child: Row(
              children: [
                const Text(
                  'LinkVendas Express',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.logout, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'ENTRAR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.phone, color: Colors.white, size: 20),
                    const SizedBox(width: 12),
                    const Icon(Icons.settings, color: Colors.white, size: 20),
                  ],
                ),
              ],
            ),
          ),
          // Seção "Adicionar Novo Item"
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Adicionar Novo Item',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.keyboard_arrow_down, color: Color(0xFF64748B)),
              ],
            ),
          ),
          // Seção "Vendas PDV"
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Vendas PDV',
                        style: TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search, color: Color(0xFF64748B), size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  decoration: const InputDecoration(
                                    hintText: 'Buscar por nome do item...',
                                    border: InputBorder.none,
                                    hintStyle: TextStyle(color: Color(0xFF64748B)),
                                  ),
                                  onChanged: _filterProducts,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Text(
                        'Descrição:',
                        style: TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Categorias
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryButton('FERRAMENTAS', false),
                        const SizedBox(width: 8),
                        _buildCategoryButton('INSTRUMENTOS MUSICAIS', false),
                        const SizedBox(width: 8),
                        _buildCategoryButton('INFORMÁTICA', false),
                        const SizedBox(width: 8),
                        _buildCategoryButton('GADGETS', false),
                        const SizedBox(width: 8),
                        _buildCategoryButton('TODOS', true),
                        const SizedBox(width: 8),
                        _buildCategoryButton('DIVERSOS', false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Produto específico (como na screenshot)
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Imagem do produto
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.image,
                                color: Color(0xFFCBD5E1),
                                size: 40,
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          // Detalhes do produto
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Quadro decorativo Beija-Flor',
                                  style: TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Preço: R\$ 100',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Text(
                                      'Vendidos: 0',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 60,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFFCBD5E1)),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '1',
                                          style: TextStyle(
                                            color: Color(0xFF1E293B),
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Categoria: Todos',
                                  style: TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Descrição',
                                  style: TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  height: 60,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: const Text(
                                    'Quadro decorativo Beija-Flor 16x9',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDBEAFE),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'EDITAR',
                                        style: TextStyle(
                                          color: Color(0xFF3B82F6),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'EXCLUIR',
                                        style: TextStyle(
                                          color: Color(0xFFEF4444),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFCD34D),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.close,
                                          color: Color(0xFF1E293B),
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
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
            ),
          ),
          // Barra de ações (como na primeira screenshot)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Color(0xFF3B82F6),
            ),
            child: Column(
              children: [
                _buildActionButton(Icons.check, 'FINALIZAR VENDA'),
                const SizedBox(height: 8),
                _buildActionButton(Icons.people, 'CLIENTES', hasDropdown: true),
                const SizedBox(height: 8),
                _buildActionButton(Icons.assessment, 'RELATÓRIO DE VENDAS'),
                const SizedBox(height: 8),
                _buildActionButton(Icons.history, 'HISTÓRICO DE VENDAS'),
                const SizedBox(height: 8),
                _buildActionButton(Icons.local_shipping, 'FORNECEDORES'),
                const SizedBox(height: 8),
                _buildActionButton(Icons.calculate, 'CÁLCULO DE FRETE'),
                const SizedBox(height: 8),
                _buildActionButton(Icons.cloud_upload, 'WORDPRESS SYNC', hasDropdown: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String category, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFCD34D) : const Color(0xFF3B82F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category,
        style: TextStyle(
          color: isSelected ? const Color(0xFF1E293B) : Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String text, {bool hasDropdown = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (hasDropdown) ...[
            const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
          ],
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
        title: const Text('Escolha a Forma de Pagamento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: discountController,
              decoration: const InputDecoration(
                labelText: 'Desconto (R\$)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: selectedPaymentMethod,
              decoration: const InputDecoration(
                labelText: 'Forma de Pagamento',
                border: OutlineInputBorder(),
              ),
              items: ['PIX', 'Dinheiro', 'Cartão'].map((method) => 
                DropdownMenuItem(value: method, child: Text(method))
              ).toList(),
              onChanged: (value) => selectedPaymentMethod = value!,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: receivedAmountController,
              decoration: const InputDecoration(
                labelText: 'Valor Recebido (R\$)',
                border: OutlineInputBorder(),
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
          ElevatedButton(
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'LinkVendas Express',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text('Venda #${sale.id.substring(0, 8)}'),
                    Text('Data: ${sale.createdAt.toString().substring(0, 19)}'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...sale.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(item.name)),
                    Text('${item.quantity}x'),
                    const SizedBox(width: 16),
                    Text('R\$ ${item.total.toStringAsFixed(2)}'),
                  ],
                ),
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
        title: const Text('Novo Cliente'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nome',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Telefone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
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

