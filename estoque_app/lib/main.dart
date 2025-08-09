import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'bootstrap.dart';
import 'features/inventory/domain/product.dart';
import 'features/sales/domain/sale.dart';
import 'features/clients/domain/client.dart';
import 'features/sales/domain/cart_item.dart';
import 'features/inventory/presentation/inventory_page.dart';
import 'features/sales/presentation/sales_page.dart';
import 'features/clients/presentation/clients_page.dart';

void main() async {
  await bootstrap();
  runApp(const ProviderScope(child: EstoqueApp()));
}

class EstoqueApp extends ConsumerWidget {
  const EstoqueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'LinkVendas Express',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: _lightTheme,
      darkTheme: _darkTheme,
      home: const MainScreen(),
    );
  }
}

final ThemeData _lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF1E3A8A), // Azul escuro
    brightness: Brightness.light,
  ),
  brightness: Brightness.light,
);

final ThemeData _darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF1E3A8A),
    brightness: Brightness.dark,
  ),
);

// Providers
final cartProvider = StateProvider<List<CartItem>>((ref) => []);
final selectedClientProvider = StateProvider<Client?>((ref) => null);

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _pages = [
    const DashboardPage(),
    const InventoryPage(),
    const SalesPage(),
    const ClientsPage(),
    const SuppliersPage(),
    const ReportsPage(),
    const SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _seedData();
  }

  void _seedData() {
    final productBox = Hive.box<Product>('products');
    final clientBox = Hive.box<Client>('clients');
    
    if (productBox.isEmpty) {
      productBox.putAll({
        '1': Product(id: '1', name: 'Notebook Dell', sku: 'NB001', price: 3500.0, stock: 5),
        '2': Product(id: '2', name: 'Mouse Wireless', sku: 'MS001', price: 89.90, stock: 20),
        '3': Product(id: '3', name: 'Teclado Mecânico', sku: 'KB001', price: 299.90, stock: 8),
        '4': Product(id: '4', name: 'Monitor 24"', sku: 'MN001', price: 799.90, stock: 3),
        '5': Product(id: '5', name: 'Webcam HD', sku: 'WC001', price: 159.90, stock: 12),
      });
    }
    
    if (clientBox.isEmpty) {
      clientBox.putAll({
        '1': Client(id: '1', name: 'João Silva', phone: '(11) 99999-9999', email: 'joao@email.com'),
        '2': Client(id: '2', name: 'Maria Santos', phone: '(11) 88888-8888', email: 'maria@email.com'),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar escura (como nas screenshots)
          Container(
            width: 280,
            color: const Color(0xFF1E293B), // Azul escuro
            child: Column(
              children: [
                // Header com logo
                Container(
                  height: 80,
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F172A),
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF334155), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.store,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'LinkVendas',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Express',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Menu Items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(8),
                    children: [
                      _buildMenuItem(0, Icons.dashboard, 'Dashboard', 'Visão geral'),
                      _buildMenuItem(1, Icons.inventory_2, 'Estoque', 'Gerenciar produtos'),
                      _buildMenuItem(2, Icons.point_of_sale, 'Vendas', 'PDV e vendas'),
                      _buildMenuItem(3, Icons.people, 'Clientes', 'Cadastro de clientes'),
                      _buildMenuItem(4, Icons.local_shipping, 'Fornecedores', 'Integração'),
                      _buildMenuItem(5, Icons.assessment, 'Relatórios', 'Análise de dados'),
                      _buildMenuItem(6, Icons.settings, 'Configurações', 'Sistema'),
                    ],
                  ),
                ),
                // User Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFF334155), width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF3B82F6),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Administrador',
                              style: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout, color: Color(0xFF94A3B8)),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC),
              child: _pages[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, IconData icon, String title, String subtitle) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : const Color(0xFF94A3B8),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFFE2E8F0),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isSelected ? const Color(0xFFCBD5E1) : const Color(0xFF64748B),
            fontSize: 12,
          ),
        ),
        selected: isSelected,
        selectedTileColor: const Color(0xFF3B82F6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onTap: () => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = Hive.box<Sale>('sales').values.toList();
    final products = Hive.box<Product>('products').values.toList();
    final clients = Hive.box<Client>('clients').values.toList();
    
    final totalSales = sales.fold(0.0, (sum, sale) => sum + sale.total);
    final totalProducts = products.length;
    final totalClients = clients.length;
    final lowStockProducts = products.where((p) => p.stock < 5).length;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Color(0xFF64748B)),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Visão Geral',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 24),
            // Stats Cards
            Row(
              children: [
                Expanded(child: _StatCard(
                  title: 'Vendas Hoje',
                  value: 'R\$ ${totalSales.toStringAsFixed(2)}',
                  icon: Icons.attach_money,
                  color: const Color(0xFF10B981),
                  subtitle: '${sales.length} vendas',
                )),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(
                  title: 'Produtos',
                  value: totalProducts.toString(),
                  icon: Icons.inventory_2,
                  color: const Color(0xFF3B82F6),
                  subtitle: '${lowStockProducts} com estoque baixo',
                )),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(
                  title: 'Clientes',
                  value: totalClients.toString(),
                  icon: Icons.people,
                  color: const Color(0xFFF59E0B),
                  subtitle: 'Cadastrados',
                )),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(
                  title: 'Estoque Baixo',
                  value: lowStockProducts.toString(),
                  icon: Icons.warning,
                  color: const Color(0xFFEF4444),
                  subtitle: 'Atenção necessária',
                )),
              ],
            ),
            const SizedBox(height: 32),
            // Recent Sales
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Vendas Recentes',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Ver todas'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: sales.isEmpty ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_outlined, size: 64, color: Color(0xFFCBD5E1)),
                      SizedBox(height: 16),
                      Text(
                        'Nenhuma venda registrada',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ) : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sales.take(10).length,
                  itemBuilder: (context, index) {
                    final sale = sales[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.receipt,
                            color: Color(0xFF3B82F6),
                          ),
                        ),
                        title: Text(
                          'Venda #${sale.id.substring(0, 8)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${sale.items.length} itens • ${sale.createdAt.toString().substring(0, 16)}'),
                        trailing: Text(
                          'R\$ ${sale.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// Placeholder pages
class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Fornecedores',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping, size: 64, color: Color(0xFFCBD5E1)),
            SizedBox(height: 16),
            Text(
              'Fornecedores',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(
              'Integração de catálogos',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            SizedBox(height: 32),
            Text(
              'Funcionalidade em desenvolvimento',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Relatórios',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assessment, size: 64, color: Color(0xFFCBD5E1)),
            SizedBox(height: 16),
            Text(
              'Relatórios',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(
              'Análise de vendas e estoque',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            SizedBox(height: 32),
            Text(
              'Funcionalidade em desenvolvimento',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Configurações',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.settings, size: 64, color: Color(0xFFCBD5E1)),
            SizedBox(height: 16),
            Text(
              'Configurações',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            Text(
              'Tema, contas e preferências',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            SizedBox(height: 32),
            Text(
              'Funcionalidade em desenvolvimento',
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }
}
