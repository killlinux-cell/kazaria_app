import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();
  
  // État
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _trendingProducts = [];
  List<ProductModel> _newProducts = [];
  List<ProductModel> _bestOffers = [];
  List<ProductModel> _allProducts = [];
  List<CategoryModel> _categories = [];
  
  bool _isLoading = false;
  String? _error;
  
  // Cache système
  bool _homeDataLoaded = false;
  DateTime? _lastHomeDataUpdate;
  static const int _cacheExpirationMinutes = 5; // Durée de vie du cache

  // Getters
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get trendingProducts => _trendingProducts;
  List<ProductModel> get newProducts => _newProducts;
  List<ProductModel> get bestOffers => _bestOffers;
  List<ProductModel> get allProducts => _allProducts;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasData => _homeDataLoaded;

  Future<void> loadHomeData({bool forceRefresh = false}) async {
    // Vérifier si les données sont en cache et toujours valides
    if (!forceRefresh && _homeDataLoaded && _lastHomeDataUpdate != null) {
      final cacheAge = DateTime.now().difference(_lastHomeDataUpdate!);
      if (cacheAge.inMinutes < _cacheExpirationMinutes) {
        print('✅ [PRODUCT_PROVIDER] Données en cache (${cacheAge.inSeconds}s)');
        return; // Utiliser les données en cache
      }
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [PRODUCT_PROVIDER] Chargement des données depuis le serveur');
      final response = await _productService.getHomeData();
      
      if (response['success']) {
        _featuredProducts = (response['featured_products'] as List)
            .map((e) => ProductModel.fromJson(e))
            .toList();
        
        _trendingProducts = (response['trending_products'] as List)
            .map((e) => ProductModel.fromJson(e))
            .toList();
        
        _newProducts = (response['new_products'] as List)
            .map((e) => ProductModel.fromJson(e))
            .toList();
        
        _bestOffers = (response['best_offers'] as List)
            .map((e) => ProductModel.fromJson(e))
            .toList();
        
        _categories = (response['categories'] as List)
            .map((e) => CategoryModel.fromJson(e))
            .toList();
        
        // Marquer les données comme chargées et mettre à jour le timestamp
        _homeDataLoaded = true;
        _lastHomeDataUpdate = DateTime.now();
        print('✅ [PRODUCT_PROVIDER] Données chargées et mises en cache');
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
      print('❌ [PRODUCT_PROVIDER] Erreur: $_error');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _productService.getCategories();
      
      if (response['success']) {
        _categories = (response['categories'] as List)
            .map((e) => CategoryModel.fromJson(e))
            .toList();
      } else {
        _error = response['message'];
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProducts({
    int? categoryId,
    String? search,
    String? sortBy,
    int page = 1,
    int limit = 20,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [PRODUCT_PROVIDER] Chargement produits...');
      
      final response = await _productService.getProducts(
        categoryId: categoryId,
        search: search,
        sortBy: sortBy,
        page: page,
        limit: limit,
      );
      
      if (response['success'] == true) {
        final productsData = response['products'];
        
        print('📊 [PRODUCT_PROVIDER] Type de products: ${productsData.runtimeType}');
        print('📊 [PRODUCT_PROVIDER] Nombre brut: ${productsData is List ? productsData.length : "pas une liste"}');
        
        if (productsData is List) {
          final List<ProductModel> parsedProducts = [];
          
          for (var i = 0; i < productsData.length; i++) {
            try {
              final productData = productsData[i];
              
              if (productData is Map<String, dynamic>) {
                parsedProducts.add(ProductModel.fromJson(productData));
              } else {
                print('⚠️ [PRODUCT_PROVIDER] Produit $i n\'est pas une Map: ${productData.runtimeType}');
              }
            } catch (e) {
              print('❌ [PRODUCT_PROVIDER] Erreur parsing produit $i: $e');
            }
          }
          
          if (page == 1) {
            _allProducts = parsedProducts;
          } else {
            _allProducts.addAll(parsedProducts);
          }
          
          print('✅ [PRODUCT_PROVIDER] ${_allProducts.length} produits dans _allProducts');
        } else {
          print('❌ [PRODUCT_PROVIDER] products n\'est pas une List!');
          _error = 'Format de données invalide';
        }
      } else {
        _error = response['message'] ?? 'Erreur inconnue';
        print('❌ [PRODUCT_PROVIDER] Erreur: $_error');
      }
    } catch (e) {
      _error = e.toString();
      print('💥 [PRODUCT_PROVIDER] Exception: $_error');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<ProductModel?> getProductDetails(int productId) async {
    try {
      final response = await _productService.getProductDetails(productId);
      
      if (response['success'] && response['product'] != null) {
        return ProductModel.fromJson(response['product']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
