import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'storage_service.dart';

class StoreService {
  static final StoreService _instance = StoreService._internal();
  factory StoreService() => _instance;
  StoreService._internal();

  final StorageService _storageService = StorageService();

  /// Headers avec token d'authentification
  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Récupérer toutes les boutiques
  Future<Map<String, dynamic>> getAllStores({
    int page = 1,
    int perPage = 20,
    String? search,
    String? category,
    String? city,
    bool verifiedOnly = false,
  }) async {
    try {
      final headers = await _getHeaders();
      
      // Construire les paramètres de requête
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (city != null && city.isNotEmpty) {
        queryParams['city'] = city;
      }
      if (verifiedOnly) {
        queryParams['verified_only'] = '1';
      }

      final uri = Uri.parse(ApiConfig.stores).replace(
        queryParameters: queryParams,
      );

      print('🔄 [STORE] Récupération des boutiques: $uri');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse API: ${response.statusCode}');
      print('📊 [STORE] Données: ${data.keys}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'stores': data['stores'] ?? data['data'] ?? [],
          'pagination': data['pagination'] ?? {},
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la récupération des boutiques',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Récupérer les détails d'une boutique
  Future<Map<String, dynamic>> getStoreDetails(int storeId) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('${ApiConfig.stores}/$storeId');

      print('🔄 [STORE] Récupération détails boutique: $storeId');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse détails: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'store': data['store'] ?? data['data'] ?? data,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la récupération des détails',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception détails: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Récupérer les produits d'une boutique
  Future<Map<String, dynamic>> getStoreProducts(
    int storeId, {
    int page = 1,
    int perPage = 20,
    String? category,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    try {
      final headers = await _getHeaders();
      
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };
      
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final uri = Uri.parse('${ApiConfig.stores}/$storeId/products').replace(
        queryParameters: queryParams,
      );

      print('🔄 [STORE] Récupération produits boutique: $storeId');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse produits: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'products': data['products'] ?? data['data'] ?? [],
          'pagination': data['pagination'] ?? {},
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la récupération des produits',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception produits: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Récupérer les boutiques populaires
  Future<Map<String, dynamic>> getPopularStores({int limit = 10}) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('${ApiConfig.stores}/popular').replace(
        queryParameters: {'limit': limit.toString()},
      );

      print('🔄 [STORE] Récupération boutiques populaires');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse populaires: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'stores': data['stores'] ?? data['data'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la récupération des boutiques populaires',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception populaires: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Récupérer les boutiques vérifiées
  Future<Map<String, dynamic>> getVerifiedStores({int limit = 10}) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('${ApiConfig.stores}/verified').replace(
        queryParameters: {'limit': limit.toString()},
      );

      print('🔄 [STORE] Récupération boutiques vérifiées');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse vérifiées: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'stores': data['stores'] ?? data['data'] ?? [],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la récupération des boutiques vérifiées',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception vérifiées: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  /// Rechercher des boutiques
  Future<Map<String, dynamic>> searchStores(
    String query, {
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('${ApiConfig.stores}/search').replace(
        queryParameters: {
          'q': query,
          'page': page.toString(),
          'per_page': perPage.toString(),
        },
      );

      print('🔄 [STORE] Recherche boutiques: $query');

      final response = await http.get(uri, headers: headers);
      final data = json.decode(response.body);

      print('📥 [STORE] Réponse recherche: ${response.statusCode}');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'stores': data['stores'] ?? data['data'] ?? [],
          'pagination': data['pagination'] ?? {},
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Erreur lors de la recherche',
        };
      }
    } catch (e) {
      print('💥 [STORE] Exception recherche: $e');
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
