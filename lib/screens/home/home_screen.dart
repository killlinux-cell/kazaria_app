import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/popup_manager_service.dart';
import '../../services/cart_reminder_service.dart';
import '../../utils/constants.dart';
import '../../widgets/modern_banner_carousel.dart';
import '../../widgets/home/category_section.dart';
import '../../widgets/home/promo_buttons.dart';
import '../../widgets/home/product_section.dart';
import '../../widgets/home/stores_section.dart';
import '../../widgets/home/promo_banner.dart';
import '../../widgets/home/top_sales_section.dart';
import '../../widgets/home/brands_section.dart';
import '../../widgets/cart_reminder_badge.dart';
import '../search/search_screen.dart';
import '../products/products_list_screen.dart';
import '../seller/seller_dashboard_screen.dart';
import '../cart/cart_screen.dart';
import '../promotions/black_friday_screen.dart';
import '../ai/ai_chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PopupManagerService _popupManager = PopupManagerService();
  final CartReminderService _cartReminder = CartReminderService();
  
  @override
  void initState() {
    super.initState();
    // Charger les données au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadHomeData();
      Provider.of<CartProvider>(context, listen: false).loadCart();
      Provider.of<FavoritesProvider>(context, listen: false).loadFavorites();
      Provider.of<StoreProvider>(context, listen: false).loadPopularStores();
      
      // Afficher les popups promotionnels (type Jumia)
      _popupManager.checkAndShowPopups(context);
      
      // Vérifier et afficher le rappel panier si nécessaire
      _checkCartReminder();
    });
  }
  
  /// Vérifier si on doit afficher le rappel panier
  Future<void> _checkCartReminder() async {
    // Attendre un peu avant de vérifier
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;
    
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    
    // Si le panier a des items
    if (cartProvider.itemCount > 0) {
      final shouldShow = await _cartReminder.shouldShowReminder();
      final wasShown = await _cartReminder.wasReminderShownToday();
      
      // Afficher le dialog si nécessaire
      if (shouldShow && !wasShown && mounted) {
        CartReminderService.showReminderDialog(
          context,
          itemCount: cartProvider.itemCount,
          totalAmount: cartProvider.total,
          onGoToCart: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            );
          },
        );
      }
    }
  }

  Widget _buildLoadingState() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.background, AppColors.surface],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              strokeWidth: 3,
            ),
            SizedBox(height: AppSizes.space4),
            Text(
              'Chargement...',
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('KAZARIA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchScreen()),
              );
            },
          ),
          CartReminderBadge(
            itemCount: cartProvider.itemCount,
            child: Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
                if (cartProvider.itemCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cartProvider.itemCount}',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
        body: RefreshIndicator(
          onRefresh: () async {
            // Force le rechargement des données depuis le serveur
            await Future.wait([
              productProvider.loadHomeData(forceRefresh: true),
              Provider.of<StoreProvider>(context, listen: false).loadPopularStores(forceRefresh: true),
              Provider.of<CartProvider>(context, listen: false).loadCart(),
              Provider.of<FavoritesProvider>(context, listen: false).loadFavorites(),
            ]);
          },
          child: productProvider.isLoading && !productProvider.hasData
              ? _buildLoadingState()
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSizes.space4),
                      
                      // Bannières promotionnelles modernes
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
                        child: ModernBannerCarousel(
                          height: 220,
                          banners: _buildModernBanners(),
                        autoPlayInterval: const Duration(seconds: 8),
                        ),
                      ),

                      const SizedBox(height: AppSizes.space4),

                      // Boutons d'accès rapide aux promotions
                      const PromoButtons(),

                      // Bouton "Ma Boutique" pour les vendeurs
                      _buildSellerStoreButton(context),

                      // 🏆 NOUVEAU : Section Top Ventes
                      const TopSalesSection(),

                      // Catégories
                      CategorySection(categories: productProvider.categories),

                      // 🏷️ NOUVEAU : Section Marques Populaires
                      const BrandsSection(),

                    // Boutiques populaires
                      const StoresSection(),

                    // Meilleures offres
                    ProductSection(
                      title: 'Meilleures offres',
                      products: productProvider.bestOffers,
                      icon: Icons.local_offer,
                      category: 'best_offers',
                    ),

                    // Produits tendances
                    ProductSection(
                      title: 'Produits tendances',
                      products: productProvider.trendingProducts,
                      icon: Icons.trending_up,
                      category: 'trending',
                    ),

                    // 🎨 Bannière publicitaire "New Arrival"
                    PromoBanner(
                      imageUrl: 'assets/images/bg-2.jpg',
                      title: 'NOUVELLE COLLECTION',
                      subtitle: 'JUSTE POUR VOUS',
                      date: 'Octobre 2025',
                      buttonText: 'Découvrir',
                      overlayColor: const Color(0xFF1A3A52),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductsListScreen(
                              title: 'Nouvelle Collection',
                              category: 'new',
                              icon: Icons.new_releases,
                            ),
                          ),
                        );
                      },
                    ),

                    // Nouveautés
                    ProductSection(
                      title: 'Nouveautés',
                      products: productProvider.newProducts,
                      icon: Icons.new_releases,
                      category: 'new',
                    ),

                    // Produits à la une
                    ProductSection(
                      title: 'À la une',
                      products: productProvider.featuredProducts,
                      icon: Icons.star,
                      category: 'featured',
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AIChatbotScreen(),
            ),
          );
        },
        icon: const Icon(Icons.smart_toy),
        label: const Text('Assistant IA'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 8,
        tooltip: 'Discuter avec l\'IA',
      ),
    );
  }

  List<ModernBannerItem> _buildModernBanners() {
    return [
      // Bannière 1 - Black Friday
      ModernBannerItem(
        gradient: const LinearGradient(
          colors: [Color(0xFF000000), Color(0xFF1A1A1A), Color(0xFF000000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        badge: '🖤 BLACK FRIDAY',
        badgeGradient: const LinearGradient(
          colors: [AppColors.warning, Colors.orange],
        ),
        title: 'BLACK FRIDAY 💛',
        subtitle: 'Jusqu\'à -80% sur des milliers de produits',
        buttonText: 'Découvrir',
        contentAlignment: CrossAxisAlignment.start,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BlackFridayScreen()),
          );
        },
      ),
      
      // Bannière 2 - Livraison gratuite
      ModernBannerItem(
        gradient: AppColors.accentGradient,
        badge: '🚚 LIVRAISON',
        badgeGradient: AppColors.primaryGradient,
        title: 'Livraison Gratuite',
        subtitle: 'Pour toute commande supérieure à 50 000 FCFA',
        buttonText: 'Commander',
        contentAlignment: CrossAxisAlignment.start,
        onTap: () {
          // Navigation vers les produits
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductsListScreen(
                title: 'Tous les produits',
                category: 'all',
                icon: Icons.shopping_bag,
              ),
            ),
          );
        },
      ),
    ];
  }

  /// Bouton "Ma Boutique" pour les vendeurs
  Widget _buildSellerStoreButton(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        
        // N'afficher le bouton que si l'utilisateur est connecté et est vendeur
        if (user == null || !user.isSeller) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingMedium,
            vertical: AppSizes.space3,
          ),
          child: Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(AppSizes.radiusLG),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SellerDashboardScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(AppSizes.radiusLG),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.paddingMedium),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSizes.space3),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.store_outlined,
                        color: AppColors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSizes.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ma Boutique',
                            style: AppTextStyles.h4.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Gérer mes produits et commandes',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
