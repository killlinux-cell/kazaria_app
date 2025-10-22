import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/store_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/popup_manager_service.dart';
import '../../utils/constants.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../widgets/product_card.dart';
import '../../widgets/modern_banner_carousel.dart';
import '../../widgets/store_card.dart';
import '../../widgets/flash_sale_banner.dart';
import '../search/search_screen.dart';
import '../products/product_details_screen.dart';
import '../products/products_list_screen.dart';
import '../categories/category_products_screen.dart';
import '../categories/categories_screen.dart';
import '../stores/stores_screen.dart';
import '../store/store_details_screen.dart';
import '../seller/seller_dashboard_screen.dart';
import '../cart/cart_screen.dart';
import '../promotions/flash_sales_screen.dart';
import '../promotions/black_friday_screen.dart';
import '../../config/api_config.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      PopupManagerService().checkAndShowPopups(context);
    });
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
          Stack(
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
                          autoPlayInterval: const Duration(seconds: 8), // Ralenti à 8 secondes
                        ),
                      ),

                      const SizedBox(height: AppSizes.space4),

                      // Boutons d'accès rapide aux promotions
                      _buildQuickPromoButtons(),

                      // Bouton "Ma Boutique" pour les vendeurs
                      _buildSellerStoreButton(context),

                    // Catégories rapides
                    if (productProvider.categories.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(AppSizes.paddingMedium),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Catégories',
                                  style: AppTextStyles.h3,
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const CategoriesScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text('Voir tout'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 120,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: productProvider.categories.length,
                                itemBuilder: (context, index) {
                                  final category = productProvider.categories[index];
                                  return _buildCategoryCard(category);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Boutiques populaires
                    _buildStoresSection(),

                    // Bannière ventes flash
                    _buildFlashSaleBanner(),

                    // Meilleures offres
                    _buildProductSection(
                      'Meilleures offres',
                      productProvider.bestOffers,
                      Icons.local_offer,
                      category: 'best_offers',
                    ),

                    // Produits tendances
                    _buildProductSection(
                      'Produits tendances',
                      productProvider.trendingProducts,
                      Icons.trending_up,
                      category: 'trending',
                    ),

                    // Nouveautés
                    _buildProductSection(
                      'Nouveautés',
                      productProvider.newProducts,
                      Icons.new_releases,
                      category: 'new',
                    ),

                    // Produits à la une
                    _buildProductSection(
                      'À la une',
                      productProvider.featuredProducts,
                      Icons.star,
                      category: 'featured',
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildCategoryCard(CategoryModel category) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CategoryProductsScreen(category: category),
          ),
        );
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSizes.radiusMedium),
                topRight: Radius.circular(AppSizes.radiusMedium),
              ),
              child: CachedNetworkImage(
                imageUrl: category.image != null 
                    ? '${ApiConfig.imageBaseUrl}/${category.image}'
                    : '${ApiConfig.imageBaseUrl}/images/categories/default.jpg',
                height: 80,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: AppColors.background,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.primary.withOpacity(0.1),
                  child: const Icon(
                    Icons.category,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  category.name,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductSection(
    String title,
    List<ProductModel> products,
    IconData icon, {
    String? category,
  }) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingMedium,
            ),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.h3,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    if (category != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductsListScreen(
                            title: title,
                            category: category,
                            icon: icon,
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Voir tout'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingMedium,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 12),
                  child: ProductCard(
                    product: products[index],
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(
                            product: products[index],
                          ),
                        ),
                      );
                    },
                    // onFavorite sera géré automatiquement par ProductCard
                  ),
                );
              },
            ),
          ),
        ],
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
      
      // Bannière 2 - Nouveautés
      ModernBannerItem(
        gradient: AppColors.primaryGradient,
        badge: 'NOUVEAUTÉ',
        badgeGradient: AppColors.secondaryGradient,
        title: 'Nouvelles Collections',
        subtitle: 'Découvrez les derniers produits arrivés',
        buttonText: 'Voir tout',
        contentAlignment: CrossAxisAlignment.center,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Navigation vers les nouveautés'),
              backgroundColor: AppColors.secondary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLG),
              ),
            ),
          );
        },
      ),
      
      // Bannière 3 - Livraison gratuite
      ModernBannerItem(
        gradient: AppColors.accentGradient,
        badge: '🚚 LIVRAISON',
        badgeGradient: AppColors.primaryGradient,
        title: 'Livraison Gratuite',
        subtitle: 'Pour toute commande supérieure à 50 000 FCFA',
        buttonText: 'Commander',
        contentAlignment: CrossAxisAlignment.start,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Navigation vers la boutique'),
              backgroundColor: AppColors.accent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLG),
              ),
            ),
          );
        },
      ),
      
      // Bannière 4 - Ventes Flash
      ModernBannerItem(
        gradient: const LinearGradient(
          colors: [AppColors.error, Color(0xFFDC2626), Color(0xFFC81E1E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        badge: '⚡ VENTES FLASH',
        badgeGradient: const LinearGradient(
          colors: [AppColors.error, AppColors.warning],
        ),
        title: 'Ventes Flash ⚡',
        subtitle: 'Offres limitées - Dépêchez-vous !',
        buttonText: 'J\'en profite',
        contentAlignment: CrossAxisAlignment.end,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FlashSalesScreen()),
          );
        },
      ),
    ];
  }

  Widget _buildStoresSection() {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, _) {

        return Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSizes.space2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                        ),
                        child: const Icon(
                          Icons.store,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSizes.space3),
                      const Text(
                        'Boutiques populaires',
                        style: AppTextStyles.h3,
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StoresScreen(),
                        ),
                      );
                    },
                    child: const Text('Voir tout'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              if (storeProvider.isLoadingPopular)
                SizedBox(
                  height: 200,
                  child: const Center(child: CircularProgressIndicator()),
                )
              else if (storeProvider.popularStores.isEmpty)
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.store_outlined,
                          color: AppColors.textMuted,
                          size: 32,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Aucune boutique disponible',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: storeProvider.popularStores.length,
                    itemBuilder: (context, index) {
                      final store = storeProvider.popularStores[index];
                      return StoreCard(
                        store: store,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StoreDetailsScreen(store: store),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickPromoButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
      child: Row(
        children: [
          // Bouton Black Friday
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BlackFridayScreen()),
                );
              },
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF000000), Color(0xFF1A1A1A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warning.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Étoiles décoratives
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Icon(
                        Icons.star,
                        color: AppColors.warning.withOpacity(0.3),
                        size: 30,
                      ),
                    ),
                    Positioned(
                      bottom: 15,
                      left: 15,
                      child: Icon(
                        Icons.star,
                        color: AppColors.warning.withOpacity(0.2),
                        size: 20,
                      ),
                    ),
                    // Contenu
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warning,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'BLACK',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'FRIDAY',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '-80%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(width: AppSizes.space3),
          
          // Bouton Ventes Flash
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FlashSalesScreen()),
                );
              },
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.error, Color(0xFFDC2626)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Pattern d'éclairs
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Icon(
                        Icons.flash_on,
                        color: Colors.white.withOpacity(0.2),
                        size: 40,
                      ),
                    ),
                    // Contenu
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.flash_on,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'VENTES',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          const Text(
                            'FLASH',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              '24H',
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlashSaleBanner() {
    return FlashSaleBanner(
      flashSales: FlashSaleData.getFlashSales(),
      onTap: () {
        // Navigation vers la page Ventes Flash
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FlashSalesScreen()),
        );
      },
    );
  }

  /// Bouton "Ma Boutique" pour les vendeurs
  Widget _buildSellerStoreButton(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        
        // Debug: Afficher les informations de l'utilisateur
        if (user != null) {
          print('🔍 [HOME] User connecté: ${user.email}');
          print('🔍 [HOME] User isSeller: ${user.isSeller}');
        } else {
          print('🔍 [HOME] Aucun utilisateur connecté');
        }
        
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

