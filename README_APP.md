# KAZARIA Marketplace - Application Mobile

## Description
Application mobile Flutter pour le marketplace multivendeur KAZARIA, permettant aux utilisateurs d'acheter des produits et aux vendeurs de gérer leurs boutiques.

## Architecture

### Structure du projet
```
lib/
├── config/          # Configuration API
├── models/          # Modèles de données
├── services/        # Services API
├── providers/       # Gestion d'état (Provider)
├── screens/         # Écrans de l'application
│   ├── auth/        # Authentification
│   ├── home/        # Accueil
│   ├── categories/  # Catégories
│   ├── products/    # Produits
│   ├── cart/        # Panier
│   ├── profile/     # Profil
│   └── search/      # Recherche
├── widgets/         # Widgets réutilisables
└── utils/           # Utilitaires
```

## Fonctionnalités principales

### ✅ Implémenté
1. **Authentification**
   - Inscription avec vérification email
   - Connexion avec code de vérification à 8 chiffres
   - Mot de passe oublié/réinitialisation
   - Gestion de session avec Sanctum

2. **Navigation principale**
   - Écran d'accueil avec produits en vedette
   - Catégories de produits
   - Panier d'achat
   - Profil utilisateur

3. **Produits**
   - Liste des produits avec filtres
   - Détails de produit avec carousel d'images
   - Gestion des favoris
   - Ajout au panier avec quantité

4. **Panier**
   - Gestion complète du panier
   - Modification des quantités
   - Calcul automatique des totaux
   - Suppression d'articles

5. **Profil utilisateur**
   - Affichage des informations
   - Modification du profil
   - Historique des commandes
   - Déconnexion

6. **Recherche**
   - Recherche de produits
   - Filtres et tri

### 🚧 À compléter
1. **Commandes**
   - Processus de checkout complet
   - Sélection d'adresse de livraison
   - Modes de paiement
   - Suivi de commande

2. **Espace vendeur**
   - Dashboard vendeur
   - Gestion des produits
   - Gestion des commandes
   - Statistiques de vente

3. **Avis et notations**
   - Système d'avis sur les produits
   - Vote utile/pas utile

4. **Notifications**
   - Push notifications
   - Notifications in-app

5. **Favoris**
   - Liste complète des favoris
   - Synchronisation avec le backend

## Configuration

### 1. Backend Laravel
Avant de lancer l'application, assurez-vous que votre backend Laravel est configuré et lancé.

**Important:** Modifiez l'URL de l'API dans `lib/config/api_config.dart`:
```dart
static const String baseUrl = 'http://YOUR_IP:8000/api';
static const String imageBaseUrl = 'http://YOUR_IP:8000';
```

Pour Android Emulator, utilisez: `http://10.0.2.2:8000`
Pour appareil physique, utilisez votre adresse IP locale

### 2. Installation des dépendances
```bash
cd kazaria_app
flutter pub get
```

### 3. Lancement de l'application
```bash
flutter run
```

## Packages utilisés

- **provider**: Gestion d'état
- **http**: Requêtes API
- **shared_preferences**: Stockage local
- **cached_network_image**: Cache d'images
- **carousel_slider**: Carousel d'images
- **image_picker**: Sélection d'images
- **intl**: Formatage des dates et prix

## API Endpoints nécessaires

### À ajouter au backend Laravel
L'application nécessite les endpoints suivants qui doivent être ajoutés au backend:

```php
// Routes publiques pour les produits
Route::get('/products', [ProductController::class, 'index']);
Route::get('/products/{id}', [ProductController::class, 'show']);
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/home-data', [HomeController::class, 'getData']);
```

## État actuel

### Routes API actuelles (backend)
✅ Authentification complète
✅ Gestion du profil
✅ Panier et favoris
✅ Commandes
✅ Avis
✅ Espace vendeur

### Routes API manquantes (à ajouter)
❌ Endpoints publics pour produits et catégories
❌ Endpoint pour données de la page d'accueil
❌ Endpoint de recherche de produits

## Prochaines étapes

1. **Backend**
   - Ajouter les routes API manquantes pour les produits
   - Ajouter endpoint de recherche
   - Compléter les endpoints de commande

2. **Frontend**
   - Implémenter le processus de checkout complet
   - Créer l'espace vendeur complet
   - Ajouter les notifications push
   - Améliorer l'UX avec animations
   - Ajouter le mode sombre

3. **Tests**
   - Tests unitaires
   - Tests d'intégration
   - Tests end-to-end

4. **Déploiement**
   - Configuration pour production
   - Publication sur Play Store
   - Publication sur App Store

## Notes importantes

1. L'application utilise Sanctum pour l'authentification
2. Les images doivent être accessibles via HTTP depuis le backend
3. Le code de vérification à 8 chiffres est envoyé par email
4. Les tokens d'authentification sont stockés localement avec `shared_preferences`

## Support

Pour toute question ou problème, consultez la documentation Laravel ou Flutter officielle.

## Licence

Propriétaire - KAZARIA Marketplace

