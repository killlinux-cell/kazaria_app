# 🎨 Guide d'Utilisation des Bannières

## 📝 Vue d'ensemble

Le composant `BannerCarousel` permet d'afficher des bannières promotionnelles attractives sur la page d'accueil avec :
- **Auto-défilement** automatique (5 secondes par défaut)
- **Indicateurs de page** animés
- **Dégradés de couleurs** personnalisables
- **Images de fond** optionnelles
- **Badges** et **boutons d'action**
- **Animations fluides**

## 🎯 Caractéristiques

### Propriétés de `BannerCarousel`

```dart
BannerCarousel(
  banners: List<BannerItem>,        // Liste des bannières
  height: 180,                       // Hauteur (par défaut: 200)
  autoPlayDuration: Duration(seconds: 5), // Durée d'affichage
)
```

### Propriétés de `BannerItem`

| Propriété | Type | Description |
|-----------|------|-------------|
| `imageUrl` | String? | URL de l'image de fond (optionnel) |
| `gradientColors` | List<Color>? | Couleurs du dégradé de fond |
| `badge` | String? | Texte du badge (ex: "NOUVEAU") |
| `badgeColor` | Color? | Couleur du badge |
| `title` | String? | Titre principal |
| `subtitle` | String? | Sous-titre/description |
| `buttonText` | String? | Texte du bouton d'action |
| `buttonColor` | Color? | Couleur du bouton |
| `alignment` | CrossAxisAlignment | Alignement du contenu (start/center/end) |
| `onTap` | VoidCallback? | Action au clic |

## 🎨 Exemples d'Utilisation

### 1. Bannière avec Dégradé Simple

```dart
BannerItem(
  gradientColors: [
    Color(0xFFFF6B6B),
    Color(0xFFFF8E53),
  ],
  title: 'Méga Soldes 🎉',
  subtitle: 'Jusqu\'à -50% sur une sélection',
  buttonText: 'Découvrir',
  onTap: () {
    // Action au clic
  },
)
```

### 2. Bannière avec Image de Fond

```dart
BannerItem(
  imageUrl: 'https://example.com/banner.jpg',
  badge: 'NOUVEAU',
  badgeColor: Colors.red,
  title: 'iPhone 15 Pro Max',
  subtitle: 'Disponible maintenant',
  buttonText: 'Commander',
  alignment: CrossAxisAlignment.end,
  onTap: () {
    // Navigation vers le produit
  },
)
```

### 3. Bannière Centrée

```dart
BannerItem(
  gradientColors: [
    Color(0xFF667EEA),
    Color(0xFF764BA2),
  ],
  badge: 'ÉVÉNEMENT',
  title: 'Black Friday',
  subtitle: 'Du 24 au 27 Novembre',
  buttonText: 'En savoir plus',
  alignment: CrossAxisAlignment.center,
  onTap: () {
    // Action
  },
)
```

### 4. Bannière Simple (Sans Bouton)

```dart
BannerItem(
  gradientColors: [
    Color(0xFF11998E),
    Color(0xFF38EF7D),
  ],
  title: 'Livraison Gratuite 🚚',
  subtitle: 'Commandes > 50 000 FCFA',
  alignment: CrossAxisAlignment.start,
  onTap: () {
    // Action
  },
)
```

## 🌈 Dégradés de Couleurs Prédéfinis

```dart
// Rouge/Orange (Soldes)
[Color(0xFFFF6B6B), Color(0xFFFF8E53)]

// Bleu/Violet (Premium)
[Color(0xFF667EEA), Color(0xFF764BA2)]

// Vert/Turquoise (Écologique)
[Color(0xFF11998E), Color(0xFF38EF7D)]

// Rose/Rouge (Flash)
[Color(0xFFF093FB), Color(0xFFF5576C)]

// Orange/Rose (Tendance)
[Color(0xFFFBDA61), Color(0xFFF76B1C)]

// Bleu clair (Moderne)
[Color(0xFF4FACFE), Color(0xFF00F2FE)]

// Violet foncé (Luxe)
[Color(0xFF5F2C82), Color(0xFF49A09D)]
```

## 🔧 Intégration dans l'Application

### Dans HomeScreen

```dart
// 1. Importer le widget
import '../../widgets/banner_carousel.dart';

// 2. Ajouter dans le build
BannerCarousel(
  height: 180,
  banners: _buildBanners(),
)

// 3. Créer la méthode
List<BannerItem> _buildBanners() {
  return [
    BannerItem(...),
    BannerItem(...),
  ];
}
```

## 🎯 Connexion avec l'API (Future)

Pour charger les bannières depuis l'API :

### 1. Créer le modèle Banner

```dart
class BannerModel {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final String? link;
  // ...
}
```

### 2. Ajouter l'endpoint dans Laravel

```php
// routes/api.php
Route::get('/banners', [BannerController::class, 'index']);
```

### 3. Charger dans Flutter

```dart
Future<List<BannerItem>> _loadBannersFromApi() async {
  final response = await apiService.get('/banners');
  return (response['banners'] as List)
      .map((json) => BannerItem(
            title: json['title'],
            subtitle: json['subtitle'],
            imageUrl: json['image_url'],
            // ...
          ))
      .toList();
}
```

## 🎨 Personnalisation Avancée

### Modifier la Durée d'Auto-défilement

```dart
BannerCarousel(
  autoPlayDuration: Duration(seconds: 3), // Plus rapide
  // ou
  autoPlayDuration: Duration(seconds: 10), // Plus lent
)
```

### Modifier la Hauteur

```dart
BannerCarousel(
  height: 220, // Plus grand
  // ou
  height: 150, // Plus petit
)
```

### Changer le Style des Indicateurs

Dans `banner_carousel.dart`, ligne 90+ :

```dart
SmoothPageIndicator(
  controller: _pageController,
  count: widget.banners.length,
  effect: WormEffect( // Au lieu de ExpandingDotsEffect
    dotColor: AppColors.white.withOpacity(0.5),
    activeDotColor: AppColors.white,
    dotHeight: 10,
    dotWidth: 10,
  ),
)
```

Autres effets disponibles :
- `ExpandingDotsEffect` (actuel)
- `WormEffect`
- `JumpingDotEffect`
- `ScaleEffect`
- `ScrollingDotsEffect`
- `SlideEffect`

## 📱 Bonnes Pratiques

1. **Limiter le nombre de bannières** : 3-5 bannières maximum
2. **Texte lisible** : Utiliser des couleurs contrastées
3. **Images optimisées** : Compresser les images pour un chargement rapide
4. **Actions claires** : Chaque bannière doit avoir un objectif précis
5. **Responsive** : Tester sur différentes tailles d'écran
6. **Performance** : Utiliser `CachedNetworkImage` pour les images

## 🎯 Cas d'Usage

- ✅ **Promotions** : Soldes, offres spéciales
- ✅ **Événements** : Black Friday, Noël, etc.
- ✅ **Nouveautés** : Nouveaux produits ou catégories
- ✅ **Services** : Livraison gratuite, garantie
- ✅ **Collections** : Mise en avant de collections
- ✅ **Partenariats** : Collaboration avec des marques

## 🚀 Améliorations Futures

- [ ] Connexion à l'API pour bannières dynamiques
- [ ] Statistiques de clics
- [ ] A/B testing des bannières
- [ ] Personnalisation par utilisateur
- [ ] Bannières géolocalisées
- [ ] Bannières vidéo

---

**Note :** Les bannières actuelles sont statiques. Pour les rendre dynamiques, ajoutez un endpoint dans l'API Laravel et chargez-les via un `BannerProvider`.

