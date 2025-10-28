import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/product_card.dart';
import '../../widgets/share_button.dart';
import '../../config/api_config.dart';
import '../../services/recent_products_service.dart';
import '../reviews/reviews_screen.dart';
import '../cart/cart_screen.dart';
import 'image_gallery_screen.dart';
import 'products_list_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentImageIndex = 0;
  int _quantity = 1;
  bool _isFavorite = false;
  late TabController _tabController;
  List<ProductModel> _similarProducts = [];
  bool _loadingSimilar = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tabController = TabController(length: 3, vsync: this);
    // Attendre que le widget soit construit avant de charger
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSimilarProducts();
      _addToRecentProducts();
      // Charger les favoris pour avoir le bon état
      Provider.of<FavoritesProvider>(context, listen: false).loadFavorites();
    });
  }

  void _addToRecentProducts() {
    // Ajouter le produit à la liste des produits récemment vus
    RecentProductsService.addRecentProduct(widget.product);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSimilarProducts() async {
    setState(() {
      _loadingSimilar = true;
    });

    try {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      await productProvider.loadProducts(
        categoryId: widget.product.categoryId,
        limit: 10,
      );

      if (mounted) {
        setState(() {
          _similarProducts = productProvider.allProducts
              .where((p) => p.id != widget.product.id)
              .take(6)
              .toList();
          _loadingSimilar = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingSimilar = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.images ?? [widget.product.image ?? ''];
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar avec image
          _buildSliverAppBar(images),

          // Contenu
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Informations principales
                _buildMainInfo(),

                const Divider(height: 32),

                // Tabs (Description, Avis, Spécifications)
                _buildTabs(),

                const Divider(height: 32),

                // Produits similaires
                _buildSimilarProducts(),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // Bottom bar
      bottomSheet: _buildBottomBar(cartProvider),
    );
  }

  Widget _buildSliverAppBar(List<String> images) {
    return SliverAppBar(
      expandedHeight: 350,
      pinned: true,
      actions: [
        // Bouton favoris
        IconButton(
          icon: Icon(
            _isFavorite ? Icons.favorite : Icons.favorite_border,
            color: _isFavorite ? AppColors.error : null,
          ),
          onPressed: () {
            setState(() {
              _isFavorite = !_isFavorite;
            });
            // TODO: API favoris
          },
        ),
        // Bouton partage
        ShareButton(
          type: 'product',
          id: widget.product.id,
          name: widget.product.name,
          storeName: widget.product.store?.name,
          slug: widget.product.slug,
          description: widget.product.description,
          isCompact: true,
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Carousel d'images
            PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentImageIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Hero(
                  tag: 'product_${widget.product.id}',
                  child: GestureDetector(
                    onTap: () {
                      // Ouvrir la galerie plein écran avec zoom
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ImageGalleryScreen(
                            images: images.map((img) => '${ApiConfig.imageBaseUrl}/$img').toList(),
                            initialIndex: index,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      color: AppColors.white,
                      padding: const EdgeInsets.all(16),
                      child: CachedNetworkImage(
                        imageUrl: '${ApiConfig.imageBaseUrl}/${images[index]}',
                        fit: BoxFit.contain, // Mieux pour ne pas déformer
                        placeholder: (context, url) => Container(
                          color: AppColors.background,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.background,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 80,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Badge VEDETTE en haut à gauche
            if (widget.product.isFeatured)
              Positioned(
                top: 120,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.warning, Colors.orange.shade700],
                    ),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warning.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.star,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'VEDETTE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Badge NOUVEAU en haut à gauche (sous VEDETTE)
            if (widget.product.isNew)
              Positioned(
                top: widget.product.isFeatured ? 170 : 120,
                left: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.success.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.new_releases,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'NOUVEAU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Badge RÉDUCTION en haut à droite
            if (widget.product.hasDiscount)
              Positioned(
                top: 120,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.error.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '-${widget.product.discountPercentage?.toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),

            // Indicateurs de page
            if (images.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: images.asMap().entries.map((entry) {
                    return Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentImageIndex == entry.key
                            ? AppColors.white
                            : AppColors.white.withOpacity(0.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nom du produit
          Text(
            widget.product.name,
            style: AppTextStyles.h2,
          ),
          const SizedBox(height: 8),

          // Note et avis
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReviewsScreen(
                    productId: widget.product.id,
                  ),
                ),
              );
            },
            child: Row(
              children: [
                RatingBarIndicator(
                  rating: widget.product.rating,
                  itemBuilder: (context, index) => const Icon(
                    Icons.star,
                    color: AppColors.warning,
                  ),
                  itemCount: 5,
                  itemSize: 20,
                  direction: Axis.horizontal,
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.product.rating} (${widget.product.reviewsCount} avis)',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.textLight,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Prix
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Helpers.formatPrice(widget.product.price),
                style: AppTextStyles.h1.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.product.hasDiscount) ...[
                const SizedBox(width: 12),
                Text(
                  Helpers.formatPrice(widget.product.oldPrice!),
                  style: AppTextStyles.body.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.textLight,
                    fontSize: 18,
                  ),
                ),
              ],
            ],
          ),
          
          // Card économies réalisées
          if (widget.product.hasDiscount)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.success.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.savings,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Vous économisez ${Helpers.formatPrice(widget.product.oldPrice! - widget.product.price)}',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          
          const SizedBox(height: 16),

          // Stock
          Row(
            children: [
              Icon(
                widget.product.isInStock ? Icons.check_circle : Icons.cancel,
                color: widget.product.isInStock
                    ? AppColors.success
                    : AppColors.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                widget.product.isInStock
                    ? 'En stock (${widget.product.stock} disponibles)'
                    : 'Rupture de stock',
                style: AppTextStyles.body.copyWith(
                  color: widget.product.isInStock
                      ? AppColors.success
                      : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          // Marque et autres infos
          if (widget.product.brand != null) ...[
            const SizedBox(height: 16),
            _buildInfoRow('Marque', widget.product.brand!),
          ],
          if (widget.product.model != null)
            _buildInfoRow('Modèle', widget.product.model!),
          if (widget.product.warranty != null)
            _buildInfoRow('Garantie', widget.product.warranty!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: AppTextStyles.body.copyWith(
              color: AppColors.textLight,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textLight,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Description'),
            Tab(text: 'Avis'),
            Tab(text: 'Détails'),
          ],
        ),
        SizedBox(
          height: 200,
          child: TabBarView(
            controller: _tabController,
            children: [
              // Description
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Text(
                  widget.product.description ?? 'Aucune description disponible.',
                  style: AppTextStyles.body,
                ),
              ),

              // Avis
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.rate_review_outlined,
                      size: 60,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${widget.product.reviewsCount} avis',
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReviewsScreen(
                              productId: widget.product.id,
                            ),
                          ),
                        );
                      },
                      child: const Text('Voir tous les avis'),
                    ),
                  ],
                ),
              ),

              // Détails techniques
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.product.brand != null)
                      _buildDetailRow('Marque', widget.product.brand!),
                    if (widget.product.model != null)
                      _buildDetailRow('Modèle', widget.product.model!),
                    _buildDetailRow('Stock', '${widget.product.stock}'),
                    if (widget.product.warranty != null)
                      _buildDetailRow('Garantie', widget.product.warranty!),
                    _buildDetailRow(
                      'Catégorie',
                      widget.product.category?.name ?? 'N/A',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textLight,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSimilarProducts() {
    if (_similarProducts.isEmpty && !_loadingSimilar) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Produits similaires',
                style: AppTextStyles.h3,
              ),
              TextButton(
                onPressed: () {
                  // Naviguer vers tous les produits de la même catégorie
                  if (widget.product.category != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductsListScreen(
                          title: widget.product.category!.name,
                          category: widget.product.categoryId.toString(),
                          icon: Icons.category,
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
        if (_loadingSimilar)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          )
        else
          SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _similarProducts.length,
              itemBuilder: (context, index) {
                return Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12),
                  child: ProductCard(
                    product: _similarProducts[index],
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailsScreen(
                            product: _similarProducts[index],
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
    );
  }

  Widget _buildBottomBar(CartProvider cartProvider) {
    final isInCart = cartProvider.isInCart(widget.product.id);
    final quantityInCart = cartProvider.getProductQuantity(widget.product.id);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Sélecteur de quantité
            if (!isInCart)
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 20),
                      onPressed: _quantity > 1
                          ? () {
                              setState(() {
                                _quantity--;
                              });
                            }
                          : null,
                      padding: const EdgeInsets.all(8),
                    ),
                    Text(
                      '$_quantity',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      onPressed: _quantity < widget.product.stock
                          ? () {
                              setState(() {
                                _quantity++;
                              });
                            }
                          : null,
                      padding: const EdgeInsets.all(8),
                    ),
                  ],
                ),
              ),

            if (!isInCart) const SizedBox(width: 12),

            // Bouton ajouter au panier
            Expanded(
              child:               CustomButton(
                text: isInCart
                    ? 'Dans le panier ($quantityInCart)'
                    : 'Ajouter au panier',
                icon: isInCart ? Icons.check_circle : Icons.shopping_cart,
                color: isInCart ? AppColors.success : null,
                onPressed: widget.product.isInStock
                    ? () async {
                        if (isInCart) {
                          // Aller au panier
                          Navigator.pop(context);
                        } else {
                          // Ajouter au panier
                          final response = await cartProvider.addToCart(
                            product: widget.product,
                            quantity: _quantity,
                          );

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                response['message'] ??
                                    'Produit ajouté au panier',
                              ),
                              backgroundColor: response['success']
                                  ? AppColors.success
                                  : AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              action: response['success']
                                  ? SnackBarAction(
                                      label: 'Voir',
                                      textColor: Colors.white,
                                      onPressed: () {
                                        // Fermer le SnackBar
                                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                        // Naviguer directement vers le panier
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const CartScreen(),
                                          ),
                                        );
                                      },
                                    )
                                  : null,
                            ),
                          );

                          if (response['success']) {
                            setState(() {
                              _quantity = 1;
                            });
                          }
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
