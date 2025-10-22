# 🚀 GUIDE D'UTILISATION - NOUVELLES FONCTIONNALITÉS

**Date** : 22 octobre 2025  
**Version** : 1.0.0

---

## 📱 CONFIGURATION DE L'APPLICATION

### 1️⃣ **Système de Localisation (i18n)**

#### Configuration dans `main.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'providers/locale_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        // ... autres providers
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, localeProvider, child) {
        return MaterialApp(
          title: 'Kazaria',
          
          // Support de la localisation
          locale: localeProvider.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('fr', ''), // Français
            Locale('en', ''), // Anglais
          ],
          
          // ... reste de la configuration
        );
      },
    );
  }
}
```

#### Utilisation dans les widgets

```dart
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MonWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Text(l10n.welcome); // Affiche "Bienvenue" en FR ou "Welcome" en EN
  }
}
```

#### Changer la langue

```dart
// Dans le screen de paramètres de langue
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

// Changer en français
context.read<LocaleProvider>().setLanguageCode('fr');

// Changer en anglais
context.read<LocaleProvider>().setLanguageCode('en');

// Obtenir la langue actuelle
final currentLanguage = context.read<LocaleProvider>().currentLanguageName;
```

---

### 2️⃣ **Galerie Plein Écran**

#### Utilisation

```dart
import '../screens/products/image_gallery_screen.dart';

// Dans votre écran de détails produit
GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageGalleryScreen(
          images: product.allImages, // Liste des URLs d'images
          initialIndex: currentImageIndex, // Index de départ (optionnel)
        ),
      ),
    );
  },
  child: Image.network(product.mainImage),
)
```

**Fonctionnalités disponibles :**
- ✅ Zoom avec pinch (0.5x à 4x)
- ✅ Pan pour déplacer l'image zoomée
- ✅ Swipe pour naviguer entre les images
- ✅ Indicateur de page
- ✅ Compteur d'images (1/5, 2/5, etc.)

---

### 3️⃣ **Sélecteur de Catégories Dynamique**

Le sélecteur de catégories charge automatiquement les catégories depuis l'API au démarrage de l'écran `add_product_screen.dart`.

**Aucune configuration supplémentaire requise** ✅

---

### 4️⃣ **Filtres par Sous-Catégorie**

Les filtres fonctionnent automatiquement dans `category_products_screen.dart`.

**Aucune configuration supplémentaire requise** ✅

---

## 🔗 UTILISATION DES NOUVELLES APIs

### 1️⃣ **Système de Partage**

```dart
import '../services/api_service.dart';

// Partager un produit
Future<void> shareProduct(int productId) async {
  final apiService = ApiService();
  final result = await apiService.get(
    '${ApiConfig.baseUrl}/share/product/$productId/link',
    requiresAuth: true,
  );
  
  if (result['success']) {
    final shareUrl = result['data']['url'];
    final title = result['data']['title'];
    
    // Utiliser share_plus pour partager
    await Share.share(
      '$title\n\nDécouvrez ce produit sur Kazaria:\n$shareUrl',
      subject: title,
    );
    
    // Tracker le partage
    await apiService.post(
      '${ApiConfig.baseUrl}/share/track',
      {'type': 'product', 'id': productId, 'platform': 'mobile'},
      requiresAuth: true,
    );
  }
}
```

---

### 2️⃣ **Système d'Avis**

```dart
import '../services/api_service.dart';

// Récupérer les avis d'un produit
Future<Map<String, dynamic>> getProductReviews(int productId) async {
  final apiService = ApiService();
  return await apiService.get(
    '${ApiConfig.baseUrl}/products/$productId/reviews',
  );
}

// Soumettre un avis
Future<Map<String, dynamic>> submitReview({
  required int productId,
  required int rating,
  required String comment,
  String? title,
  List<File>? images,
}) async {
  final apiService = ApiService();
  
  // TODO: Implémenter l'upload d'images si nécessaire
  
  return await apiService.post(
    '${ApiConfig.baseUrl}/reviews',
    {
      'product_id': productId,
      'rating': rating,
      'title': title,
      'comment': comment,
    },
    requiresAuth: true,
  );
}

// Voter sur un avis
Future<void> voteOnReview(int reviewId, bool isHelpful) async {
  final apiService = ApiService();
  await apiService.post(
    '${ApiConfig.baseUrl}/reviews/$reviewId/vote',
    {'vote': isHelpful ? 'helpful' : 'not_helpful'},
  );
}
```

---

### 3️⃣ **Gestion des Adresses**

```dart
import '../services/api_service.dart';

// Service d'adresses
class AddressService {
  final ApiService _apiService = ApiService();
  
  // Récupérer toutes les adresses
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/addresses',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return List<Map<String, dynamic>>.from(result['data']);
    }
    return [];
  }
  
  // Ajouter une adresse
  Future<Map<String, dynamic>> addAddress({
    required String name,
    required String phone,
    required String address,
    required String city,
    required String country,
    String? region,
    String? postalCode,
    bool isDefault = false,
  }) async {
    return await _apiService.post(
      '${ApiConfig.baseUrl}/addresses',
      {
        'name': name,
        'phone': phone,
        'address': address,
        'city': city,
        'region': region,
        'postal_code': postalCode,
        'country': country,
        'is_default': isDefault,
      },
      requiresAuth: true,
    );
  }
  
  // Mettre à jour une adresse
  Future<Map<String, dynamic>> updateAddress(int id, Map<String, dynamic> data) async {
    return await _apiService.put(
      '${ApiConfig.baseUrl}/addresses/$id',
      data,
      requiresAuth: true,
    );
  }
  
  // Supprimer une adresse
  Future<Map<String, dynamic>> deleteAddress(int id) async {
    return await _apiService.delete(
      '${ApiConfig.baseUrl}/addresses/$id',
      requiresAuth: true,
    );
  }
  
  // Définir comme adresse par défaut
  Future<Map<String, dynamic>> setDefaultAddress(int id) async {
    return await _apiService.post(
      '${ApiConfig.baseUrl}/addresses/$id/set-default',
      {},
      requiresAuth: true,
    );
  }
}
```

---

### 4️⃣ **Formulaire de Contact**

```dart
import '../services/api_service.dart';

// Envoyer un message de contact
Future<Map<String, dynamic>> sendContactMessage({
  required String name,
  required String email,
  required String subject,
  required String message,
}) async {
  final apiService = ApiService();
  
  return await apiService.post(
    '${ApiConfig.baseUrl}/contact',
    {
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
    },
  );
}
```

---

### 5️⃣ **Système de Points**

```dart
import '../services/api_service.dart';

// Service de fidélité
class LoyaltyService {
  final ApiService _apiService = ApiService();
  
  // Récupérer les points
  Future<Map<String, dynamic>> getPoints() async {
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/loyalty/points',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return result['data'];
      // {
      //   'points': 1250,
      //   'total_earned': 2500,
      //   'total_spent': 1250,
      //   'level': 'silver'
      // }
    }
    return {};
  }
  
  // Récupérer l'historique
  Future<List<Map<String, dynamic>>> getHistory() async {
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/loyalty/history',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return List<Map<String, dynamic>>.from(result['data']);
    }
    return [];
  }
  
  // Récupérer les règles
  Future<Map<String, dynamic>> getRules() async {
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/loyalty/rules',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return result['data'];
    }
    return {};
  }
  
  // Utiliser des points
  Future<Map<String, dynamic>> usePoints(int points, {int? orderId}) async {
    return await _apiService.post(
      '${ApiConfig.baseUrl}/loyalty/use-points',
      {
        'points': points,
        'order_id': orderId,
      },
      requiresAuth: true,
    );
  }
}
```

---

### 6️⃣ **Notifications**

```dart
import '../services/api_service.dart';

// Service de notifications
class NotificationService {
  final ApiService _apiService = ApiService();
  
  // Récupérer les notifications
  Future<Map<String, dynamic>> getNotifications({bool unreadOnly = false}) async {
    final queryParam = unreadOnly ? '?unread_only=true' : '';
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/notifications$queryParam',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return {
        'notifications': result['data'],
        'unread_count': result['unread_count'],
      };
    }
    return {'notifications': [], 'unread_count': 0};
  }
  
  // Marquer comme lu
  Future<void> markAsRead(int notificationId) async {
    await _apiService.post(
      '${ApiConfig.baseUrl}/notifications/mark-read/$notificationId',
      {},
      requiresAuth: true,
    );
  }
  
  // Marquer tout comme lu
  Future<void> markAllAsRead() async {
    await _apiService.post(
      '${ApiConfig.baseUrl}/notifications/mark-all-read',
      {},
      requiresAuth: true,
    );
  }
  
  // Sauvegarder le token FCM
  Future<void> saveFcmToken(String token, String deviceType) async {
    await _apiService.post(
      '${ApiConfig.baseUrl}/notifications/fcm-token',
      {
        'token': token,
        'device_type': deviceType, // 'android' ou 'ios'
      },
      requiresAuth: true,
    );
  }
  
  // Récupérer les préférences
  Future<Map<String, dynamic>> getPreferences() async {
    final result = await _apiService.get(
      '${ApiConfig.baseUrl}/notifications/preferences',
      requiresAuth: true,
    );
    
    if (result['success']) {
      return result['data'];
    }
    return {};
  }
  
  // Mettre à jour les préférences
  Future<void> updatePreferences(Map<String, bool> preferences) async {
    await _apiService.post(
      '${ApiConfig.baseUrl}/notifications/preferences',
      preferences,
      requiresAuth: true,
    );
  }
}
```

---

## 🔥 CONFIGURATION FIREBASE (Notifications Push)

### 1. Créer un projet Firebase

1. Allez sur [Firebase Console](https://console.firebase.google.com/)
2. Créez un nouveau projet "Kazaria"
3. Ajoutez une application Android et iOS

### 2. Configuration Android

1. Téléchargez `google-services.json`
2. Placez-le dans `kazaria_app/android/app/`

### 3. Configuration iOS

1. Téléchargez `GoogleService-Info.plist`
2. Placez-le dans `kazaria_app/ios/Runner/`

### 4. Configuration Backend

1. Téléchargez la clé de compte de service (JSON)
2. Renommez-la en `firebase-credentials.json`
3. Placez-la dans `storage/app/firebase-credentials.json`

---

## 📧 CONFIGURATION EMAIL (Support Client)

Dans le fichier `.env` à la racine du projet Laravel :

```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=votre-email@gmail.com
MAIL_PASSWORD=votre-mot-de-passe-app
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=noreply@kazaria.com
MAIL_FROM_NAME="Kazaria Marketplace"

# Email du support
MAIL_SUPPORT_EMAIL=support@kazaria.com
```

---

## ✅ CHECKLIST DE DÉPLOIEMENT

### Backend Laravel

- [ ] Exécuter `php artisan migrate` (tables déjà existantes)
- [ ] Vérifier la configuration `.env` (email, Firebase)
- [ ] Tester les routes API avec Postman/Insomnia
- [ ] Configurer le cron pour les tâches planifiées

### Frontend Flutter

- [x] `flutter pub get` ✅
- [x] `flutter gen-l10n` ✅
- [ ] Configurer Firebase (google-services.json + GoogleService-Info.plist)
- [ ] Tester sur Android/iOS
- [ ] Vérifier les permissions (caméra, stockage, notifications)

---

## 🎯 PRÊT À LANCER !

Toutes les fonctionnalités sont maintenant implémentées et prêtes à être utilisées. Bon développement ! 🚀

---

**Développé avec ❤️ pour Kazaria Marketplace**

