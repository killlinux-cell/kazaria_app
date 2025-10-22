import 'package:flutter/material.dart';
import '../models/store_model.dart';
import '../services/store_service.dart';

class StoreProvider with ChangeNotifier {
  final StoreService _storeService = StoreService();

  // État des boutiques
  List<StoreModel> _stores = [];
  List<StoreModel> _popularStores = [];
  List<StoreModel> _verifiedStores = [];
  StoreModel? _selectedStore;
  List<StoreModel> _searchResults = [];

  // État de chargement
  bool _isLoading = false;
  bool _isLoadingPopular = false;
  bool _isLoadingVerified = false;
  bool _isLoadingDetails = false;
  bool _isSearching = false;
  
  // Contrôle des chargements
  bool _popularStoresLoaded = false;
  bool _verifiedStoresLoaded = false;

  // Erreurs
  String? _error;
  String? _searchError;

  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMoreData = false;

  // Filtres
  String _selectedCategory = '';
  String _selectedCity = '';
  bool _verifiedOnly = false;

  // Getters
  List<StoreModel> get stores => _stores;
  List<StoreModel> get popularStores => _popularStores;
  List<StoreModel> get verifiedStores => _verifiedStores;
  StoreModel? get selectedStore => _selectedStore;
  List<StoreModel> get searchResults => _searchResults;

  bool get isLoading => _isLoading;
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingVerified => _isLoadingVerified;
  bool get isLoadingDetails => _isLoadingDetails;
  bool get isSearching => _isSearching;

  String? get error => _error;
  String? get searchError => _searchError;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMoreData => _hasMoreData;

  String get selectedCategory => _selectedCategory;
  String get selectedCity => _selectedCity;
  bool get verifiedOnly => _verifiedOnly;

  int get storesCount => _stores.length;
  int get popularStoresCount => _popularStores.length;
  int get verifiedStoresCount => _verifiedStores.length;

  /// Charger toutes les boutiques
  Future<void> loadStores({
    bool refresh = false,
    String? category,
    String? city,
    bool verifiedOnly = false,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _stores.clear();
      _error = null;
    }

    _isLoading = true;
    _selectedCategory = category ?? '';
    _selectedCity = city ?? '';
    _verifiedOnly = verifiedOnly;
    notifyListeners();

    try {
      print('🔄 [STORE_PROVIDER] Chargement des boutiques (page $_currentPage)');

      final response = await _storeService.getAllStores(
        page: _currentPage,
        category: category,
        city: city,
        verifiedOnly: verifiedOnly,
      );

      if (response['success']) {
        final List<dynamic> storesData = response['stores'] ?? [];
        final List<StoreModel> newStores = storesData
            .map((store) => StoreModel.fromJson(store))
            .toList();

        if (refresh) {
          _stores = newStores;
        } else {
          _stores.addAll(newStores);
        }

        // Gestion de la pagination
        final pagination = response['pagination'] ?? {};
        _totalPages = pagination['last_page'] ?? 1;
        _hasMoreData = _currentPage < _totalPages;

        print('✅ [STORE_PROVIDER] Boutiques chargées: ${_stores.length}');
      } else {
        _error = response['message'] ?? 'Erreur lors du chargement des boutiques';
        print('❌ [STORE_PROVIDER] Erreur: $_error');
      }
    } catch (e) {
      _error = e.toString();
      print('💥 [STORE_PROVIDER] Exception: $_error');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Charger la page suivante
  Future<void> loadMoreStores() async {
    if (_hasMoreData && !_isLoading) {
      _currentPage++;
      await loadStores();
    }
  }

  /// Charger les boutiques populaires
  Future<void> loadPopularStores({bool forceRefresh = false}) async {
    // Vérifier le cache sauf si on force le rafraîchissement
    if (!forceRefresh && (_isLoadingPopular || _popularStoresLoaded)) {
      print('🚫 [STORE_PROVIDER] Boutiques populaires déjà en cache');
      return;
    }
    
    print('🔄 [STORE_PROVIDER] Début chargement boutiques populaires');
    _isLoadingPopular = true;
    notifyListeners();

    try {
      final response = await _storeService.getPopularStores();

      if (response['success']) {
        final List<dynamic> storesData = response['stores'] ?? [];
        _popularStores = storesData
            .map((store) => StoreModel.fromJson(store))
            .toList();

        _popularStoresLoaded = true;
        print('✅ [STORE_PROVIDER] Boutiques populaires chargées: ${_popularStores.length}');
      } else {
        print('❌ [STORE_PROVIDER] Erreur populaires: ${response['message']}');
      }
    } catch (e) {
      print('💥 [STORE_PROVIDER] Exception populaires: $e');
    }

    _isLoadingPopular = false;
    notifyListeners();
  }

  /// Charger les boutiques vérifiées
  Future<void> loadVerifiedStores() async {
    _isLoadingVerified = true;
    notifyListeners();

    try {
      print('🔄 [STORE_PROVIDER] Chargement boutiques vérifiées');

      final response = await _storeService.getVerifiedStores();

      if (response['success']) {
        final List<dynamic> storesData = response['stores'] ?? [];
        _verifiedStores = storesData
            .map((store) => StoreModel.fromJson(store))
            .toList();

        print('✅ [STORE_PROVIDER] Boutiques vérifiées chargées: ${_verifiedStores.length}');
      } else {
        print('❌ [STORE_PROVIDER] Erreur vérifiées: ${response['message']}');
      }
    } catch (e) {
      print('💥 [STORE_PROVIDER] Exception vérifiées: $e');
    }

    _isLoadingVerified = false;
    notifyListeners();
  }

  /// Charger les détails d'une boutique
  Future<void> loadStoreDetails(int storeId) async {
    _isLoadingDetails = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [STORE_PROVIDER] Chargement détails boutique: $storeId');

      final response = await _storeService.getStoreDetails(storeId);

      if (response['success']) {
        _selectedStore = StoreModel.fromJson(response['store']);
        print('✅ [STORE_PROVIDER] Détails boutique chargés');
      } else {
        _error = response['message'] ?? 'Erreur lors du chargement des détails';
        print('❌ [STORE_PROVIDER] Erreur détails: $_error');
      }
    } catch (e) {
      _error = e.toString();
      print('💥 [STORE_PROVIDER] Exception détails: $_error');
    }

    _isLoadingDetails = false;
    notifyListeners();
  }

  /// Rechercher des boutiques
  Future<void> searchStores(String query) async {
    if (query.trim().isEmpty) {
      _searchResults.clear();
      _searchError = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    try {
      print('🔄 [STORE_PROVIDER] Recherche boutiques: $query');

      final response = await _storeService.searchStores(query);

      if (response['success']) {
        final List<dynamic> storesData = response['stores'] ?? [];
        _searchResults = storesData
            .map((store) => StoreModel.fromJson(store))
            .toList();

        print('✅ [STORE_PROVIDER] Recherche terminée: ${_searchResults.length} résultats');
      } else {
        _searchError = response['message'] ?? 'Erreur lors de la recherche';
        print('❌ [STORE_PROVIDER] Erreur recherche: $_searchError');
      }
    } catch (e) {
      _searchError = e.toString();
      print('💥 [STORE_PROVIDER] Exception recherche: $_searchError');
    }

    _isSearching = false;
    notifyListeners();
  }

  /// Effacer les résultats de recherche
  void clearSearch() {
    _searchResults.clear();
    _searchError = null;
    notifyListeners();
  }

  /// Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Effacer l'erreur de recherche
  void clearSearchError() {
    _searchError = null;
    notifyListeners();
  }

  /// Obtenir une boutique par ID
  StoreModel? getStoreById(int storeId) {
    try {
      return _stores.firstWhere((store) => store.id == storeId);
    } catch (e) {
      return null;
    }
  }

  /// Obtenir une boutique populaire par ID
  StoreModel? getPopularStoreById(int storeId) {
    try {
      return _popularStores.firstWhere((store) => store.id == storeId);
    } catch (e) {
      return null;
    }
  }

  /// Obtenir une boutique vérifiée par ID
  StoreModel? getVerifiedStoreById(int storeId) {
    try {
      return _verifiedStores.firstWhere((store) => store.id == storeId);
    } catch (e) {
      return null;
    }
  }

  /// Vérifier si une boutique est dans les favoris (si applicable)
  bool isStoreFavorited(int storeId) {
    // TODO: Implémenter si nécessaire
    return false;
  }

  /// Actualiser toutes les données
  Future<void> refreshAll() async {
    await Future.wait([
      loadStores(refresh: true),
      loadPopularStores(),
      loadVerifiedStores(),
    ]);
  }

  @override
  void dispose() {
    super.dispose();
  }
}
