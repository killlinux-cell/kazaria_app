import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/seller_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../config/api_config.dart';
import 'seller_products_screen.dart';
import 'seller_orders_screen.dart';
import 'seller_store_settings_complete_screen.dart';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final sellerProvider = Provider.of<SellerProvider>(context, listen: false);
    await sellerProvider.loadStats();
    await sellerProvider.loadStoreInfo();
    await sellerProvider.loadRecentOrders(); // Charger les commandes récentes
  }

  Future<void> _refresh() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Dashboard Vendeur',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.logout();
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Consumer<SellerProvider>(
          builder: (context, sellerProvider, child) {
            if (sellerProvider.isLoading && sellerProvider.stats == null) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête boutique
                  _buildStoreHeader(sellerProvider),
                  
                  const SizedBox(height: AppSizes.space6),
                  
                  // Statistiques
                  _buildStats(sellerProvider),
                  
                  const SizedBox(height: AppSizes.space6),
                  
                  // Actions rapides
                  _buildQuickActions(),
                  
                  const SizedBox(height: AppSizes.space6),
                  
                  // Commandes récentes
                  _buildRecentOrders(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStoreHeader(SellerProvider sellerProvider) {
    final storeInfo = sellerProvider.storeInfo;
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        boxShadow: AppShadows.shadowMD,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Logo de la boutique
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                  boxShadow: AppShadows.shadowSM,
                ),
                child: storeInfo?['logo'] != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                        child: Image.network(
                          '${ApiConfig.imageBaseUrl}/${storeInfo!['logo']}',
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.store,
                        size: 30,
                        color: AppColors.primary,
                      ),
              ),
              
              const SizedBox(width: AppSizes.space3),
              
              // Infos boutique
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      storeInfo?['name'] ?? 'Ma Boutique',
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (storeInfo?['is_verified'] == true) ...[
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: AppColors.white,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          storeInfo?['is_verified'] == true ? 'Vérifié' : 'Non vérifié',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Bouton paramètres
              IconButton(
                icon: const Icon(
                  Icons.settings,
                  color: AppColors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SellerStoreSettingsCompleteScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStats(SellerProvider sellerProvider) {
    final stats = sellerProvider.stats;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiques',
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: AppSizes.space3),
        
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Produits',
                value: stats?['total_products']?.toString() ?? '0',
                icon: Icons.inventory_2_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSizes.space3),
            Expanded(
              child: _buildStatCard(
                title: 'Commandes',
                value: stats?['total_orders']?.toString() ?? '0',
                icon: Icons.shopping_bag_outlined,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: AppSizes.space3),
        
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Revenus',
                value: '${stats?['total_sales'] ?? '0'} CFA',
                icon: Icons.attach_money,
                color: AppColors.warning,
                isLarge: true,
              ),
            ),
            const SizedBox(width: AppSizes.space3),
            Expanded(
              child: _buildStatCard(
                title: 'En attente',
                value: stats?['pending_orders']?.toString() ?? '0',
                icon: Icons.pending_outlined,
                color: AppColors.info,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool isLarge = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        boxShadow: AppShadows.shadowSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMD),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSizes.space2),
          
          Text(
            value,
            style: TextStyle(
              fontSize: isLarge ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          
          Text(
            title,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: AppTextStyles.h3.copyWith(
            color: AppColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
        
        const SizedBox(height: AppSizes.space3),
        
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                title: 'Produits',
                icon: Icons.inventory_2_outlined,
                color: AppColors.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SellerProductsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSizes.space3),
            Expanded(
              child: _buildActionCard(
                title: 'Commandes',
                icon: Icons.shopping_bag_outlined,
                color: AppColors.success,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SellerOrdersScreen(),
                    ),
                  ).then((_) {
                    // Rafraîchir le dashboard au retour
                    _loadData();
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLG),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
          boxShadow: AppShadows.shadowSM,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),
            
            const SizedBox(height: AppSizes.space2),
            
            Text(
              title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    return Consumer<SellerProvider>(
      builder: (context, sellerProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Commandes récentes',
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SellerOrdersScreen(),
                      ),
                    ).then((_) {
                      // Rafraîchir le dashboard au retour
                      _loadData();
                    });
                  },
                  child: Text(
                    'Voir tout',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppSizes.space3),
            
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                boxShadow: AppShadows.shadowSM,
              ),
              child: sellerProvider.recentOrders.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.paddingLarge),
                        child: Text(
                          'Aucune commande récente',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    )
                  : Column(
                      children: sellerProvider.recentOrders.map((order) {
                        return _buildOrderCard(order);
                      }).toList(),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderCard(dynamic order) {
    return GestureDetector(
      onTap: () {
        // Naviguer vers l'écran des commandes pour voir les détails et gérer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SellerOrdersScreen(),
          ),
        ).then((_) {
          // Rafraîchir le dashboard au retour
          _loadData();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSizes.paddingMedium),
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          border: Border.all(color: AppColors.grey200),
        ),
        child: Row(
          children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getOrderStatusColor(order['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  ),
                  child: Icon(
                    _getOrderStatusIcon(order['status']),
                    color: _getOrderStatusColor(order['status']),
                    size: 24,
                  ),
                ),
            const SizedBox(width: AppSizes.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${order['order_number']}',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order['customer_name'] ?? 'Client',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMedium,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order['items_count'] ?? 0} article(s)',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getPaymentMethodLabel(order['payment_method']),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_formatPrice(order['total'] ?? 0)} FCFA',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _getOrderStatusColor(order['status']).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getOrderStatusLabel(order['status']),
                    style: AppTextStyles.caption.copyWith(
                      color: _getOrderStatusColor(order['status']),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getOrderStatusColor(String? status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'processing':
        return AppColors.info;
      case 'delivered':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textLight;
    }
  }

  String _getOrderStatusLabel(String? status) {
    switch (status) {
      case 'pending':
        return 'En attente';
      case 'processing':
        return 'En préparation';
      case 'delivered':
        return 'Livrée & Payée';
      case 'cancelled':
        return 'Annulée';
      default:
        return 'Inconnu';
    }
  }

  IconData _getOrderStatusIcon(String? status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'processing':
        return Icons.inventory_2_outlined;
      case 'delivered':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  String _getPaymentMethodLabel(String? paymentMethod) {
    switch (paymentMethod) {
      case 'cash_on_delivery':
        return 'À la livraison';
      case 'mobile_money':
        return 'Mobile Money';
      case 'card':
        return 'Carte bancaire';
      case 'bank_transfer':
        return 'Virement bancaire';
      default:
        return 'Non spécifié';
    }
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    
    if (price is String) {
      // Si c'est déjà une String, essayer de la convertir en double puis formater
      try {
        final doubleValue = double.parse(price);
        return doubleValue.toStringAsFixed(0);
      } catch (e) {
        // Si la conversion échoue, retourner la string telle quelle
        return price;
      }
    } else if (price is double || price is int) {
      return price.toStringAsFixed(0);
    }
    
    return '0';
  }
}