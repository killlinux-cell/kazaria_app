import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/product_card.dart';
import '../products/product_details_screen.dart';

class CategoryProductsScreen extends StatefulWidget {
  final CategoryModel category;

  const CategoryProductsScreen({
    super.key,
    required this.category,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String _sortBy = 'created_at';
  int? _selectedSubcategoryId;
  bool _isLoading = false;
  List<ProductModel> _products = [];
  int _currentPage = 1;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (refresh) {
        _currentPage = 1;
        _products = [];
        _hasMore = true;
      }
    });

    try {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      
      // Si une sous-catégorie est sélectionnée, on l'utilise, sinon on utilise la catégorie principale
      final categoryIdToUse = _selectedSubcategoryId ?? widget.category.id;
      
      await productProvider.loadProducts(
        categoryId: categoryIdToUse,
        sortBy: _sortBy,
        page: _currentPage,
      );

      if (mounted) {
        setState(() {
          if (refresh) {
            _products = productProvider.allProducts;
          } else {
            _products.addAll(productProvider.allProducts);
          }
          _hasMore = productProvider.allProducts.length >= 20;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    }
  }

  void _loadMore() {
    if (!_isLoading && _hasMore) {
      setState(() {
        _currentPage++;
      });
      _loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          // Bouton de tri
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
              });
              _loadProducts(refresh: true);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'created_at',
                child: Text('Plus récents'),
              ),
              const PopupMenuItem(
                value: 'price_asc',
                child: Text('Prix croissant'),
              ),
              const PopupMenuItem(
                value: 'price_desc',
                child: Text('Prix décroissant'),
              ),
              const PopupMenuItem(
                value: 'rating',
                child: Text('Meilleures notes'),
              ),
              const PopupMenuItem(
                value: 'popular',
                child: Text('Plus populaires'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres de sous-catégories
          if (widget.category.subcategories != null &&
              widget.category.subcategories!.isNotEmpty)
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.category.subcategories!.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildSubcategoryChip(
                      'Tous',
                      null,
                      _selectedSubcategoryId == null,
                    );
                  }
                  final subcategory = widget.category.subcategories![index - 1];
                  return _buildSubcategoryChip(
                    subcategory.name,
                    subcategory.id,
                    _selectedSubcategoryId == subcategory.id,
                  );
                },
              ),
            ),

          // Nombre de résultats
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_products.length} produit${_products.length > 1 ? 's' : ''}',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
                const Spacer(),
                Text(
                  _getSortLabel(),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),

          // Liste des produits
          Expanded(
            child: _isLoading && _products.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_bag_outlined,
                              size: 80,
                              color: AppColors.textLight.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucun produit trouvé',
                              style: AppTextStyles.h3.copyWith(
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadProducts(refresh: true),
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _products.length + (_hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _products.length) {
                              // Loader pour charger plus
                              if (!_isLoading) {
                                _loadMore();
                              }
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final product = _products[index];
                            return ProductCard(
                              product: product,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailsScreen(
                                      product: product,
                                    ),
                                  ),
                                );
                              },
                              // onFavorite sera géré automatiquement par ProductCard
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubcategoryChip(String label, int? subcategoryId, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedSubcategoryId = selected ? subcategoryId : null;
          });
          // Recharger les produits avec le nouveau filtre
          _loadProducts(refresh: true);
        },
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.background,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.white : AppColors.textDark,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  String _getSortLabel() {
    switch (_sortBy) {
      case 'price_asc':
        return 'Prix ↑';
      case 'price_desc':
        return 'Prix ↓';
      case 'rating':
        return 'Note ⭐';
      case 'popular':
        return 'Populaire 🔥';
      default:
        return 'Récents 🆕';
    }
  }
}

