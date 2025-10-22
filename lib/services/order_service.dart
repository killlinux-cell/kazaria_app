import 'api_service.dart';
import '../config/api_config.dart';

class OrderService {
  final ApiService _apiService = ApiService();

  /// Créer une nouvelle commande
  Future<Map<String, dynamic>> createOrder({
    required String shippingName,
    required String shippingEmail,
    required String shippingPhone,
    required String shippingAddress,
    required String shippingCity,
    required String shippingCountry,
    required String paymentMethod,
    String? shippingPostalCode,
    String? customerNotes,
  }) async {
    try {
      return await _apiService.post(
        ApiConfig.createOrder,
        {
          'shipping_name': shippingName,
          'shipping_email': shippingEmail,
          'shipping_phone': shippingPhone,
          'shipping_address': shippingAddress,
          'shipping_city': shippingCity,
          'shipping_country': shippingCountry,
          'shipping_postal_code': shippingPostalCode,
          'payment_method': paymentMethod,
          'customer_notes': customerNotes,
        },
        requiresAuth: true,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Obtenir les commandes de l'utilisateur
  Future<Map<String, dynamic>> getMyOrders() async {
    try {
      return await _apiService.get(
        ApiConfig.myOrders,
        requiresAuth: true,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Obtenir les détails d'une commande
  Future<Map<String, dynamic>> getOrderDetails(int orderId) async {
    try {
      return await _apiService.get(
        '${ApiConfig.orderDetails}/$orderId',
        requiresAuth: true,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Annuler une commande
  Future<Map<String, dynamic>> cancelOrder(int orderId) async {
    try {
      return await _apiService.post(
        '${ApiConfig.orderDetails}/$orderId/cancel',
        {},
        requiresAuth: true,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Récupérer les commandes de l'utilisateur
  Future<Map<String, dynamic>> getUserOrders() async {
    try {
      return await _apiService.get(
        ApiConfig.getUserOrders,
        requiresAuth: true,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }
}

