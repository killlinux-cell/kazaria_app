import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isSeller => _user?.isSeller ?? false;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isAuthenticated = await _authService.isAuthenticated();
      if (_isAuthenticated) {
        _user = await _authService.getCurrentUser();
        
        // Rafraîchir les données utilisateur depuis le serveur
        final response = await _authService.getMe();
        if (response['success'] && response['user'] != null) {
          _user = UserModel.fromJson(response['user']);
        }
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> register({
    required String nom,
    required String prenoms,
    required String email,
    required String password,
    required String telephone,
    bool newsletter = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.register(
        nom: nom,
        prenoms: prenoms,
        email: email,
        password: password,
        telephone: telephone,
        newsletter: newsletter,
      );

      if (response['success']) {
        if (response['user'] != null) {
          _user = UserModel.fromJson(response['user']);
        }
        _isAuthenticated = true;
      } else {
        _error = response['message'];
      }

      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    print('🔵 [AUTH_PROVIDER] Début login pour: $email');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 [AUTH_PROVIDER] Appel authService.login()');
      final response = await _authService.login(
        email: email,
        password: password,
      );

      print('📊 [AUTH_PROVIDER] Réponse API: ${response['success']}');
      print('📊 [AUTH_PROVIDER] Message: ${response['message']}');
      
      if (response['success']) {
        print('✅ [AUTH_PROVIDER] Login API réussi');
        if (response['user'] != null) {
          print('👤 [AUTH_PROVIDER] User data reçu: ${response['user']}');
          print('🔑 [AUTH_PROVIDER] Token reçu: ${response['token'] != null ? "OUI" : "NON"}');
        } else {
          print('⚠️ [AUTH_PROVIDER] Pas de user data dans la réponse');
        }
      } else {
        print('❌ [AUTH_PROVIDER] Login API échoué');
        _error = response['message'];
      }

      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      print('❌ [AUTH_PROVIDER] Exception: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyLoginCode({
    required String email,
    required String code,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _authService.verifyLoginCode(
        email: email,
        code: code,
      );

      if (response['success']) {
        if (response['user'] != null) {
          _user = UserModel.fromJson(response['user']);
        }
        _isAuthenticated = true;
      } else {
        _error = response['message'];
      }

      _isLoading = false;
      notifyListeners();
      return response;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': e.toString()};
    }
  }



  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    
    _user = null;
    _isAuthenticated = false;
    _error = null;
    
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Mettre à jour le profil utilisateur
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      print('🔄 [PROFIL] Mise à jour du profil');
      print('📊 [PROFIL] Données reçues: $data');
      
      // Ajouter l'email de l'utilisateur courant si non fourni
      final email = data['email'] ?? _user?.email ?? '';
      
      print('📧 [PROFIL] Email utilisé: $email');
      
      // Convertir les données du Map aux paramètres nommés
      final response = await _authService.updateProfile(
        nom: data['name']?.toString().split(' ').last ?? '',
        prenoms: data['name']?.toString().split(' ').first ?? '',
        email: email,
        telephone: data['telephone'] ?? '',
        adresse: data['adresse']?.toString().trim().isEmpty == true ? null : data['adresse']?.toString().trim(),
        ville: data['ville']?.toString().trim().isEmpty == true ? null : data['ville']?.toString().trim(),
        codePostal: data['code_postal']?.toString().trim().isEmpty == true ? null : data['code_postal']?.toString().trim(),
        pays: data['pays']?.toString().trim().isEmpty == true ? null : data['pays']?.toString().trim(),
        bio: data['bio']?.toString().trim().isEmpty == true ? null : data['bio']?.toString().trim(),
      );
      
      print('📥 [PROFIL] Réponse API: $response');
      
      if (response['success'] && response['user'] != null) {
        _user = UserModel.fromJson(response['user']);
        notifyListeners();
        print('✅ [PROFIL] Profil mis à jour avec succès');
      } else {
        print('❌ [PROFIL] Erreur API: ${response['message']}');
      }
      
      return response;
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Changer le mot de passe
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    try {
      return await _authService.changePassword(
        currentPassword: oldPassword,
        newPassword: newPassword,
      );
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Mettre à jour la photo de profil
  Future<Map<String, dynamic>> updateProfilePhoto(File photo) async {
    try {
      return await _authService.updateProfilePhoto(photo);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Obtenir les commandes de l'utilisateur
  Future<Map<String, dynamic>> getMyOrders() async {
    try {
      return await _authService.getMyOrders();
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Obtenir les favoris de l'utilisateur
  Future<Map<String, dynamic>> getFavorites() async {
    try {
      return await _authService.getFavorites();
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Ajouter/Retirer un favori
  Future<Map<String, dynamic>> toggleFavorite(int productId) async {
    try {
      return await _authService.toggleFavorite(productId);
    } catch (e) {
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Renvoyer le code de vérification
  Future<Map<String, dynamic>> resendVerificationCode(String email) async {
    try {
      print('🔄 [AUTH] Renvoi du code de vérification pour: $email');
      
      final response = await _authService.resendVerificationCode(email: email);
      
      if (response['success']) {
        print('✅ [AUTH] Code renvoyé avec succès');
      } else {
        print('❌ [AUTH] Erreur renvoi code: ${response['message']}');
      }
      
      return response;
    } catch (e) {
      print('💥 [AUTH] Exception renvoi code: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Demander la réinitialisation du mot de passe
  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      print('🔄 [AUTH] Demande de réinitialisation pour: $email');
      
      final response = await _authService.forgotPassword(email: email);
      
      if (response['success']) {
        print('✅ [AUTH] Email de réinitialisation envoyé');
      } else {
        print('❌ [AUTH] Erreur réinitialisation: ${response['message']}');
      }
      
      return response;
    } catch (e) {
      print('💥 [AUTH] Exception réinitialisation: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Réinitialiser le mot de passe avec le token
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String token,
    required String password,
  }) async {
    try {
      print('🔄 [AUTH] Réinitialisation du mot de passe pour: $email');
      
      final response = await _authService.resetPassword(
        email: email,
        token: token,
        password: password,
      );
      
      if (response['success']) {
        print('✅ [AUTH] Mot de passe réinitialisé avec succès');
      } else {
        print('❌ [AUTH] Erreur réinitialisation: ${response['message']}');
      }
      
      return response;
    } catch (e) {
      print('💥 [AUTH] Exception réinitialisation: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Récupérer les commandes de l'utilisateur
  Future<List<OrderModel>> getUserOrders() async {
    try {
      final orderService = OrderService();
      final response = await orderService.getUserOrders();
      
      if (response['success'] && response['orders'] != null) {
        final List<dynamic> ordersData = response['orders'];
        return ordersData.map((json) => OrderModel.fromJson(json)).toList();
      } else {
        print('❌ [AUTH] Erreur récupération commandes: ${response['message']}');
        return [];
      }
    } catch (e) {
      print('💥 [AUTH] Exception récupération commandes: $e');
      return [];
    }
  }
}

