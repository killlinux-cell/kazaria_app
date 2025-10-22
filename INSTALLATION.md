# Guide d'installation - KAZARIA Marketplace App

## 🚀 Installation rapide

### Prérequis

1. **Flutter SDK** (version 3.9.2 ou supérieure)
   ```bash
   flutter --version
   ```

2. **Android Studio** ou **Xcode** (pour iOS)

3. **Backend Laravel** configuré et lancé

### Étapes d'installation

#### 1. Cloner et naviguer vers le projet
```bash
cd kazaria_marketplace/kazaria_app
```

#### 2. Installer les dépendances
```bash
flutter pub get
```

#### 3. Configurer l'URL de l'API

Modifiez le fichier `lib/config/api_config.dart`:

```dart
// Pour émulateur Android
static const String baseUrl = 'http://10.0.2.2:8000/api';
static const String imageBaseUrl = 'http://10.0.2.2:8000';

// Pour appareil physique (remplacez par votre IP)
static const String baseUrl = 'http://192.168.1.X:8000/api';
static const String imageBaseUrl = 'http://192.168.1.X:8000';
```

#### 4. Vérifier la configuration
```bash
flutter doctor
```

#### 5. Lancer l'application

**Android Emulator:**
```bash
flutter run
```

**Appareil physique:**
```bash
# Activer le mode développeur sur votre appareil
# Connecter via USB
flutter run
```

**iOS Simulator (Mac uniquement):**
```bash
flutter run -d ios
```

## 🔧 Configuration du Backend

### Routes API nécessaires

Assurez-vous que votre backend Laravel expose ces endpoints:

**Authentification:**
- POST `/api/register`
- POST `/api/login`
- POST `/api/verify-login-code`
- POST `/api/forgot-password`
- POST `/api/reset-password`
- GET `/api/me` (authentifié)
- POST `/api/logout` (authentifié)

**Produits (à ajouter si manquants):**
- GET `/api/products`
- GET `/api/products/{id}`
- GET `/api/categories`
- GET `/api/home-data`

**Panier:**
- GET `/api/cart`
- POST `/api/cart/add`
- PUT `/api/cart/update/{id}`
- DELETE `/api/cart/remove/{id}`

**Commandes:**
- POST `/api/orders/create` (authentifié)
- GET `/api/orders/my-orders` (authentifié)

**Profil:**
- POST `/api/profile/update` (authentifié)
- POST `/api/profile/change-password` (authentifié)

## 📱 Lancement du Backend

### 1. Configurer le .env Laravel
```bash
cd kazaria_marketplace
cp .env.example .env
php artisan key:generate
```

### 2. Configurer la base de données
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=kazaria
DB_USERNAME=root
DB_PASSWORD=
```

### 3. Migrer la base de données
```bash
php artisan migrate --seed
```

### 4. Lancer le serveur Laravel
```bash
php artisan serve
```

Le serveur sera accessible sur `http://localhost:8000`

### 5. Obtenir votre adresse IP locale

**Windows:**
```bash
ipconfig
```

**Mac/Linux:**
```bash
ifconfig | grep "inet "
```

Notez votre adresse IP (ex: 192.168.1.X) et utilisez-la dans la configuration Flutter.

## 🐛 Résolution des problèmes

### Erreur "Connection refused"
- ✅ Vérifiez que Laravel est lancé (`php artisan serve`)
- ✅ Vérifiez l'URL dans `api_config.dart`
- ✅ Pour Android Emulator, utilisez `10.0.2.2` au lieu de `localhost`
- ✅ Pour appareil physique, utilisez votre IP locale

### Erreur "CORS policy"
Ajoutez dans `config/cors.php`:
```php
'paths' => ['api/*', 'sanctum/csrf-cookie'],
'allowed_origins' => ['*'],
```

### Images ne s'affichent pas
- ✅ Vérifiez que les images sont dans `public/images/`
- ✅ Créez un lien symbolique: `php artisan storage:link`
- ✅ Vérifiez les permissions: `chmod -R 755 storage public`

### Erreur "Token not found"
- ✅ Vérifiez que Sanctum est configuré
- ✅ Vérifiez que l'utilisateur est connecté
- ✅ Effacez les données de l'app et reconnectez-vous

## 📦 Build pour production

### Android APK
```bash
flutter build apk --release
```
APK généré dans: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (Play Store)
```bash
flutter build appbundle --release
```

### iOS (Mac uniquement)
```bash
flutter build ios --release
```

## 🎨 Personnalisation

### Couleurs de l'app
Modifiez `lib/utils/constants.dart`:
```dart
class AppColors {
  static const Color primary = Color(0xFFFF6B35); // Votre couleur
  static const Color secondary = Color(0xFF2C3E50);
  // ...
}
```

### Nom de l'application
- **Android:** `android/app/src/main/AndroidManifest.xml`
- **iOS:** `ios/Runner/Info.plist`

### Icône de l'application
1. Placez votre icône dans `assets/images/icon.png`
2. Installez: `flutter pub add flutter_launcher_icons`
3. Générez: `flutter pub run flutter_launcher_icons`

## 📚 Commandes utiles

```bash
# Nettoyer le build
flutter clean

# Récupérer les dépendances
flutter pub get

# Vérifier les problèmes
flutter doctor

# Voir les appareils connectés
flutter devices

# Voir les logs
flutter logs

# Hot reload (pendant l'exécution)
# Appuyez sur 'r'

# Hot restart (pendant l'exécution)
# Appuyez sur 'R'
```

## 🔐 Sécurité en production

1. **Utilisez HTTPS** pour l'API en production
2. **Activez l'obfuscation** du code:
   ```bash
   flutter build apk --obfuscate --split-debug-info=/<project-dir>/debug-info
   ```
3. **Configurez ProGuard** pour Android
4. **Stockez les secrets** de manière sécurisée

## 💡 Conseils

- Utilisez un appareil physique pour tester les performances réelles
- Testez sur différentes tailles d'écran
- Vérifiez la consommation de batterie
- Testez sans connexion internet
- Utilisez Flutter DevTools pour le debugging

## 📞 Support

En cas de problème:
1. Consultez la documentation Flutter: https://flutter.dev/docs
2. Vérifiez les issues GitHub
3. Contactez l'équipe de développement

---

**Bon développement ! 🚀**

