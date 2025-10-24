import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/local_notification_service.dart';

/// Service pour rappeler à l'utilisateur de finaliser son panier
class CartReminderService {
  static final CartReminderService _instance = CartReminderService._internal();
  factory CartReminderService() => _instance;
  CartReminderService._internal();

  final LocalNotificationService _notificationService = LocalNotificationService();
  Timer? _reminderTimer;
  
  static const String _lastCartUpdateKey = 'last_cart_update';
  static const String _reminderShownKey = 'reminder_shown_today';
  
  // Délai avant d'afficher le rappel (en minutes)
  static const int reminderDelayMinutes = 30; // 30 minutes
  
  // Délai pour la notification (en heures)
  static const int notificationDelayHours = 2; // 2 heures

  /// Démarrer le tracking du panier
  Future<void> startTracking({required int itemCount}) async {
    if (itemCount > 0) {
      // Sauvegarder le timestamp du dernier ajout
      await _saveLastCartUpdate();
      
      // Planifier le rappel
      _scheduleReminder(itemCount);
    } else {
      // Annuler les rappels si le panier est vide
      cancelAllReminders();
    }
  }

  /// Planifier un rappel
  void _scheduleReminder(int itemCount) {
    // Annuler le timer précédent
    _reminderTimer?.cancel();
    
    // Créer un nouveau timer
    _reminderTimer = Timer(
      const Duration(minutes: reminderDelayMinutes),
      () => _showInAppReminder(itemCount),
    );
    
    // Planifier aussi une notification locale
    _scheduleNotification(itemCount);
  }

  /// Afficher le rappel in-app (à implémenter dans l'app)
  Future<void> _showInAppReminder(int itemCount) async {
    // Cette méthode sera appelée par l'app pour afficher un dialog
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final shownToday = prefs.getString(_reminderShownKey) == today;
    
    if (!shownToday) {
      // Marquer comme montré aujourd'hui
      await prefs.setString(_reminderShownKey, today);
      
      // L'app écoutera cet événement via un callback
      print('📢 Rappel: Vous avez $itemCount article(s) dans votre panier');
    }
  }

  /// Planifier une notification locale
  Future<void> _scheduleNotification(int itemCount) async {
    try {
      // Utiliser un timer pour afficher la notification après un délai
      Timer(
        const Duration(hours: notificationDelayHours),
        () async {
          await _notificationService.showNotification(
            title: '🛒 Votre panier vous attend !',
            body: 'Vous avez $itemCount article(s) en attente. Finalisez votre commande maintenant !',
            payload: 'cart_reminder',
          );
        },
      );
    } catch (e) {
      print('Erreur notification panier: $e');
    }
  }

  /// Vérifier si un rappel doit être affiché
  Future<bool> shouldShowReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getString(_lastCartUpdateKey);
    
    if (lastUpdate == null) return false;
    
    final lastUpdateTime = DateTime.parse(lastUpdate);
    final now = DateTime.now();
    final difference = now.difference(lastUpdateTime);
    
    // Afficher le rappel si plus de 30 minutes
    return difference.inMinutes >= reminderDelayMinutes;
  }

  /// Vérifier si le rappel a déjà été montré aujourd'hui
  Future<bool> wasReminderShownToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final shownToday = prefs.getString(_reminderShownKey);
    
    return shownToday == today;
  }

  /// Sauvegarder le timestamp du dernier ajout au panier
  Future<void> _saveLastCartUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCartUpdateKey, DateTime.now().toIso8601String());
  }

  /// Marquer le panier comme validé (annuler les rappels)
  Future<void> cartValidated() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_lastCartUpdateKey);
    await prefs.remove(_reminderShownKey);
    cancelAllReminders();
  }

  /// Annuler tous les rappels
  void cancelAllReminders() {
    _reminderTimer?.cancel();
    _reminderTimer = null;
  }

  /// Obtenir le temps écoulé depuis le dernier ajout
  Future<Duration?> getTimeSinceLastUpdate() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getString(_lastCartUpdateKey);
    
    if (lastUpdate == null) return null;
    
    final lastUpdateTime = DateTime.parse(lastUpdate);
    return DateTime.now().difference(lastUpdateTime);
  }

  /// Afficher un dialog de rappel (à appeler depuis l'app)
  static Future<void> showReminderDialog(
    BuildContext context, {
    required int itemCount,
    required double totalAmount,
    required VoidCallback onGoToCart,
  }) async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        contentPadding: EdgeInsets.zero,
        content: Container(
          width: double.maxFinite,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icône
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 40,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 16),
              
              // Titre
              const Text(
                '🛒 Votre panier vous attend !',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Message
              Text(
                'Vous avez $itemCount article(s) pour un total de ${totalAmount.toStringAsFixed(0)} FCFA',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              
              const Text(
                'Finalisez votre commande avant que les articles ne soient épuisés !',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              
              // Boutons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Plus tard'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onGoToCart();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Voir le panier',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Afficher une notification de rappel immédiate (pour test)
  Future<void> showImmediateReminder(int itemCount) async {
    await _notificationService.showNotification(
      title: '🛒 N\'oubliez pas votre panier !',
      body: 'Vous avez $itemCount article(s) en attente. Finalisez votre commande !',
      payload: 'cart_reminder',
    );
  }
}

