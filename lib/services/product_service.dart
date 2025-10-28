import '../config/api_config.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService = ApiService();
  
  // Note: Ces endpoints doivent être ajoutés au backend Laravel
  // Pour l'instant nous utilisons l'URL de base
  
  Future<Map<String, dynamic>> getHomeData() async {
    try {
      return await _apiService.get('${ApiConfig.baseUrl}/home-data');
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getCategories() async {
    try {
      return await _apiService.get('${ApiConfig.baseUrl}/categories');
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getProducts({
    int? categoryId,
    String? search,
    String? sortBy,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (categoryId != null) {
        queryParams['category_id'] = categoryId.toString();
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
        print('🔍 [PRODUCT_SERVICE] Recherche: "$search"');
      }
      if (sortBy != null) {
        queryParams['sort_by'] = sortBy;
      }

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${e.value}')
          .join('&');

      final url = '${ApiConfig.baseUrl}/products?$queryString';
      print('📡 [PRODUCT_SERVICE] URL: $url');
      
      final result = await _apiService.get(url);
      
      if (result['success'] == true) {
        final productCount = result['products'] != null ? (result['products'] as List).length : 0;
        print('✅ [PRODUCT_SERVICE] Résultats: $productCount produits');
      } else {
        print('❌ [PRODUCT_SERVICE] Erreur: ${result['message']}');
      }
      
      return result;
    } catch (e) {
      print('💥 [PRODUCT_SERVICE] Exception: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getProductDetails(int productId) async {
    try {
      return await _apiService.get('${ApiConfig.baseUrl}/products/$productId');
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> searchProducts(String query) async {
    try {
      return await getProducts(search: query);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

