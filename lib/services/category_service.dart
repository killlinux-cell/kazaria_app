import '../config/api_config.dart';
import '../models/category_model.dart';
import 'api_service.dart';

class CategoryService {
  final ApiService _apiService = ApiService();

  /// Récupérer toutes les catégories avec leurs sous-catégories
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _apiService.get(ApiConfig.categories);
      
      if (response['success'] == true && response['categories'] != null) {
        final categoriesData = response['categories'] as List;
        return categoriesData
            .map((json) => CategoryModel.fromJson(json))
            .toList();
      }
      
      return [];
    } catch (e) {
      print('❌ [CATEGORY_SERVICE] Erreur récupération catégories: $e');
      return [];
    }
  }

  /// Récupérer une catégorie par ID
  Future<CategoryModel?> getCategoryById(int id) async {
    try {
      final response = await _apiService.get('${ApiConfig.categories}/$id');
      
      if (response['success'] == true && response['category'] != null) {
        return CategoryModel.fromJson(response['category']);
      }
      
      return null;
    } catch (e) {
      print('❌ [CATEGORY_SERVICE] Erreur récupération catégorie: $e');
      return null;
    }
  }

  /// Récupérer les sous-catégories d'une catégorie
  Future<List<SubcategoryModel>> getSubcategories(int categoryId) async {
    try {
      final category = await getCategoryById(categoryId);
      return category?.subcategories ?? [];
    } catch (e) {
      print('❌ [CATEGORY_SERVICE] Erreur récupération sous-catégories: $e');
      return [];
    }
  }
}

