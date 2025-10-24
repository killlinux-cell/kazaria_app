import 'package:flutter/foundation.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../services/cart_service.dart';
import '../services/cart_reminder_service.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();
  final CartReminderService _reminderService = CartReminderService();
  
  List<CartItemModel> _items = [];
  bool _isLoading = false;
  String? _error;
  String? _promoCode;
  double _discount = 0.0;
  double _shippingCost = 0.0;
  double _tax = 0.0;
  
  // Getters
  List<CartItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get promoCode => _promoCode;
  double get discount => _discount;
  double get shippingCost => _shippingCost;
  double get tax => _tax;
  
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  
  double get subtotal => _items.fold(
    0.0,
    (sum, item) => sum + item.total,
  );
  
  double get total => subtotal + _shippingCost - _discount; // Taxes retirées
  
  /// Charger le panier depuis l'API
  Future<void> loadCart() async {
    print('🔄 [CART] Chargement du panier...');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _cartService.getCart();
      print('📥 [CART] Réponse getCart: $response');
      
      if (response['success']) {
        final cartModel = CartModel.fromJson(response['cart']);
        _items = cartModel.items;
        _discount = cartModel.discount;
        _shippingCost = cartModel.shippingCost;
        _tax = cartModel.tax;
        _promoCode = response['promo_code'];
        print('✅ [CART] Panier chargé: ${_items.length} articles');
        print('📊 [CART] Total: ${cartModel.total}');
      } else {
        _error = response['message'];
        print('❌ [CART] Erreur lors du chargement: $_error');
      }
    } catch (e) {
      _error = e.toString();
      print('💥 [CART] Exception lors du chargement: $_error');
    }

    _isLoading = false;
    notifyListeners();
    
    // Démarrer le tracking du panier pour les rappels
    _reminderService.startTracking(itemCount: itemCount);
  }

  /// Ajouter un produit au panier
  Future<Map<String, dynamic>> addToCart({
    required ProductModel product,
    required int quantity,
  }) async {
    print('🛒 [CART] Tentative d\'ajout au panier');
    print('📦 [CART] Produit: ${product.name} (ID: ${product.id})');
    print('🔢 [CART] Quantité: $quantity');
    
    try {
      // Vérifier si le produit est déjà dans le panier
      final existingIndex = _items.indexWhere(
        (item) => item.productId == product.id,
      );
      
      print('🔍 [CART] Produit déjà dans le panier? ${existingIndex != -1}');

      if (existingIndex != -1) {
        // Mettre à jour la quantité
        print('➕ [CART] Mise à jour de la quantité existante');
        return await updateQuantity(
          _items[existingIndex].id,
          _items[existingIndex].quantity + quantity,
        );
      }

      // Ajouter via l'API
      print('🌐 [CART] Appel API addToCart...');
      final response = await _cartService.addToCart(
        productId: product.id,
        quantity: quantity,
      );
      
      print('📥 [CART] Réponse API: $response');

      if (response['success']) {
        print('✅ [CART] Succès API! Rechargement du panier...');
        // Recharger le panier
        await loadCart();
        print('🔄 [CART] Panier rechargé. Items: ${_items.length}');
        return {'success': true, 'message': 'Produit ajouté au panier'};
      } else {
        print('❌ [CART] Échec API: ${response['message']}');
        return response;
      }
    } catch (e) {
      print('💥 [CART] Exception: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Mettre à jour la quantité d'un produit
  Future<Map<String, dynamic>> updateQuantity(int cartItemId, int quantity) async {
    if (quantity <= 0) {
      return await removeFromCart(cartItemId);
    }

    try {
      final response = await _cartService.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );

      if (response['success']) {
        // Mettre à jour localement
        final index = _items.indexWhere((item) => item.id == cartItemId);
        if (index != -1) {
          _items[index] = _items[index].copyWith(quantity: quantity);
          notifyListeners();
        }
        return {'success': true, 'message': 'Quantité mise à jour'};
      } else {
        return response;
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Incrémenter la quantité
  Future<void> incrementQuantity(int cartItemId) async {
    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index != -1) {
      final item = _items[index];
      if (item.product != null && item.quantity < item.product!.stock) {
        await updateQuantity(cartItemId, item.quantity + 1);
      }
    }
  }

  /// Décrémenter la quantité
  Future<void> decrementQuantity(int cartItemId) async {
    final index = _items.indexWhere((item) => item.id == cartItemId);
    if (index != -1) {
      final item = _items[index];
      await updateQuantity(cartItemId, item.quantity - 1);
    }
  }

  /// Supprimer un produit du panier
  Future<Map<String, dynamic>> removeFromCart(int cartItemId) async {
    try {
      final response = await _cartService.removeFromCart(cartItemId);

      if (response['success']) {
        _items.removeWhere((item) => item.id == cartItemId);
        notifyListeners();
        return {'success': true, 'message': 'Produit retiré du panier'};
      } else {
        return response;
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Vider le panier
  Future<Map<String, dynamic>> clearCart() async {
    try {
      final response = await _cartService.clearCart();

      if (response['success']) {
        _items.clear();
        _promoCode = null;
        _discount = 0.0;
        notifyListeners();
        return {'success': true, 'message': 'Panier vidé'};
      } else {
        return response;
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Appliquer un code promo
  Future<Map<String, dynamic>> applyPromoCode(String code) async {
    try {
      final response = await _cartService.applyPromoCode(code);

      if (response['success']) {
        _promoCode = code;
        _discount = response['discount']?.toDouble() ?? 0.0;
        notifyListeners();
        return {
          'success': true,
          'message': 'Code promo appliqué : ${response['discount_percentage']}% de réduction'
        };
      } else {
        return response;
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Retirer le code promo
  Future<Map<String, dynamic>> removePromoCode() async {
    try {
      final response = await _cartService.removePromoCode();

      if (response['success']) {
        _promoCode = null;
        _discount = 0.0;
        notifyListeners();
        return {'success': true, 'message': 'Code promo retiré'};
      } else {
        return response;
      }
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Vérifier si un produit est dans le panier
  bool isInCart(int productId) {
    return _items.any((item) => item.productId == productId);
  }

  /// Obtenir la quantité d'un produit dans le panier
  int getProductQuantity(int productId) {
    try {
      final item = _items.firstWhere(
        (item) => item.productId == productId,
      );
      return item.quantity;
    } catch (e) {
      return 0;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
