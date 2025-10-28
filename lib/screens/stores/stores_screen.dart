import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/store_provider.dart';
import '../../utils/constants.dart';
import '../../config/api_config.dart';
import '../search/search_screen.dart';
import '../store/store_details_screen.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Charger les données initiales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storeProvider = Provider.of<StoreProvider>(context, listen: false);
      storeProvider.refreshAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boutiques', style: TextStyle(color: Colors.white,),),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            color: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchScreen(),
                ),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.white,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white.withOpacity(0.7),
          tabs: const [
            Tab(text: 'Toutes'),
            Tab(text: 'Populaires'),
            Tab(text: 'Vérifiées'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllStoresTab(),
          _buildPopularStoresTab(),
          _buildVerifiedStoresTab(),
        ],
      ),
    );
  }

  Widget _buildAllStoresTab() {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, _) {
        if (storeProvider.isLoading && storeProvider.stores.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (storeProvider.error != null && storeProvider.stores.isEmpty) {
          return _buildErrorState(storeProvider.error!, () {
            storeProvider.loadStores(refresh: true);
          });
        }

        if (storeProvider.stores.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => storeProvider.loadStores(refresh: true),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            itemCount: storeProvider.stores.length + (storeProvider.hasMoreData ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == storeProvider.stores.length) {
                // Bouton "Charger plus"
                return _buildLoadMoreButton(storeProvider);
              }

              final store = storeProvider.stores[index];
              return _buildStoreCard(store);
            },
          ),
        );
      },
    );
  }

  Widget _buildPopularStoresTab() {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, _) {
        if (storeProvider.isLoadingPopular && storeProvider.popularStores.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (storeProvider.popularStores.isEmpty) {
          return _buildEmptyState(message: 'Aucune boutique populaire pour le moment');
        }

        return RefreshIndicator(
          onRefresh: () => storeProvider.loadPopularStores(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            itemCount: storeProvider.popularStores.length,
            itemBuilder: (context, index) {
              final store = storeProvider.popularStores[index];
              return _buildStoreCard(store);
            },
          ),
        );
      },
    );
  }

  Widget _buildVerifiedStoresTab() {
    return Consumer<StoreProvider>(
      builder: (context, storeProvider, _) {
        if (storeProvider.isLoadingVerified && storeProvider.verifiedStores.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (storeProvider.verifiedStores.isEmpty) {
          return _buildEmptyState(message: 'Aucune boutique vérifiée pour le moment');
        }

        return RefreshIndicator(
          onRefresh: () => storeProvider.loadVerifiedStores(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            itemCount: storeProvider.verifiedStores.length,
            itemBuilder: (context, index) {
              final store = storeProvider.verifiedStores[index];
              return _buildStoreCard(store);
            },
          ),
        );
      },
    );
  }

  Widget _buildStoreCard(dynamic store) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.space4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusXL),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSizes.radiusXL),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StoreDetailsScreen(store: store),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            child: Row(
              children: [
                // Logo de la boutique
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                    color: AppColors.background,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                    child: _buildStoreLogo(store),
                  ),
                ),
                const SizedBox(width: AppSizes.space4),

                // Informations de la boutique
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom et badges
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              store.name,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (store.isVerified) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.space2,
                                vertical: AppSizes.space1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified,
                                    color: AppColors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Vérifiée',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSizes.space2),
                          ],
                          if (store.isOfficial) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.space2,
                                vertical: AppSizes.space1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: AppColors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Officielle',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSizes.space2),

                      // Description
                      if (store.description != null && store.description!.isNotEmpty)
                        Text(
                          store.description!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: AppSizes.space2),

                      // Statistiques
                      Row(
                        children: [
                          _buildStatItem(
                            Icons.inventory,
                            '${store.totalProducts}',
                            'Produits',
                          ),
                          const SizedBox(width: AppSizes.space4),
                          _buildStatItem(
                            Icons.shopping_bag,
                            '${store.totalOrders}',
                            'Commandes',
                          ),
                          const SizedBox(width: AppSizes.space4),
                          _buildStatItem(
                            Icons.star,
                            store.rating.toStringAsFixed(1),
                            'Note',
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
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: 4),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMoreButton(StoreProvider storeProvider) {
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      child: ElevatedButton(
        onPressed: storeProvider.isLoading ? null : () => storeProvider.loadMoreStores(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingMedium),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLG),
          ),
        ),
        child: storeProvider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              )
            : const Text('Charger plus'),
      ),
    );
  }

  Widget _buildErrorState(String error, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingLarge),
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: 64,
              ),
            ),
            const SizedBox(height: AppSizes.space4),
            Text(
              'Erreur de chargement',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSizes.space2),
            Text(
              error,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.space4),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({String? message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingLarge),
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.store_outlined,
                color: AppColors.textMuted,
                size: 64,
              ),
            ),
            const SizedBox(height: AppSizes.space4),
            Text(
              'Aucune boutique',
              style: AppTextStyles.h3.copyWith(
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSizes.space2),
            Text(
              message ?? 'Aucune boutique disponible pour le moment',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreLogo(store) {
    // Construction de l'URL du logo avec fallback
    final String logoUrl = store.logoUrl?.isNotEmpty == true
        ? store.logoUrl!
        : (store.logo?.isNotEmpty == true
            ? '${ApiConfig.imageBaseUrl}/storage/${store.logo}'
            : '${ApiConfig.imageBaseUrl}/images/LOGO.jpg');

    return CachedNetworkImage(
      imageUrl: logoUrl + '?v=${DateTime.now().millisecondsSinceEpoch}',
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: AppColors.background,
        child: const Icon(
          Icons.store,
          color: AppColors.textMuted,
          size: 40,
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: AppColors.background,
        child: const Icon(
          Icons.store,
          color: AppColors.textMuted,
          size: 40,
        ),
      ),
    );
  }
}
