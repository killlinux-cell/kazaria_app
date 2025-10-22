# 🎨 INTÉGRATION DES POPUPS - GUIDE RAPIDE

**Date** : 22 octobre 2025  
**Système** : Popups promotionnels type Jumia

---

## ✅ CE QUI EST PRÊT

✅ **Backend** : Table banners créée, API fonctionnelle  
✅ **Frontend** : Services et widgets créés  
✅ **Popup de test** : Créé et actif  

---

## 🚀 INTÉGRATION DANS L'APP

### **Option 1 : Afficher au lancement de l'app (Recommandé)**

Ajoutez dans votre **HomeScreen** ou **SplashScreen** :

**Fichier** : `lib/screens/home_screen.dart`

```dart
import '../services/popup_manager_service.dart';

class HomeScreen extends StatefulWidget {
  // ...
}

class _HomeScreenState extends State<HomeScreen> {
  final PopupManagerService _popupManager = PopupManagerService();

  @override
  void initState() {
    super.initState();
    
    // Afficher les popups après le chargement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _popupManager.checkAndShowPopups(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Votre UI normale
    return Scaffold(
      // ...
    );
  }
}
```

**C'est tout ! 3 lignes de code seulement !** ✨

---

### **Option 2 : Afficher manuellement**

Si vous voulez contrôler quand afficher :

```dart
import '../services/popup_manager_service.dart';

// Dans un bouton ou événement
ElevatedButton(
  onPressed: () {
    PopupManagerService().checkAndShowPopups(context);
  },
  child: const Text('Voir les offres'),
),
```

---

### **Option 3 : Afficher un popup spécifique**

```dart
import '../widgets/promo_popup_dialog.dart';
import '../models/banner_model.dart';

// Créer et afficher directement
final banner = BannerModel(
  id: 1,
  title: '🎉 Promo',
  description: 'Super offre !',
  image: 'https://...',
  type: 'popup',
  actionType: 'none',
  isActive: true,
  displayFrequency: 'always',
  targetAudience: 'all',
  priority: 1,
);

PromoPopupDialog.show(context, banner);
```

---

## 🧪 TESTER MAINTENANT

### **1. Le popup de test est déjà créé** ✅

```
✅ Popup de bienvenue créé !
   Type: popup
   Fréquence: always (s'affiche à chaque lancement)
```

### **2. Ajoutez le code dans HomeScreen**

Trouvez votre fichier **home_screen.dart** et ajoutez les 3 lignes :

```dart
import '../services/popup_manager_service.dart';

@override
void initState() {
  super.initState();
  
  // Ajoutez cette ligne :
  WidgetsBinding.instance.addPostFrameCallback((_) {
    PopupManagerService().checkAndShowPopups(context);
  });
}
```

### **3. Relancez l'app**

```
R    ← Hot Restart
```

### **4. Résultat**

✅ **2 secondes après le lancement** → 🎨 **Popup s'affiche !**

---

## 🎨 CE QUE VOUS VERREZ

```
┌─────────────────────────────┐
│              X              │
├─────────────────────────────┤
│                             │
│  [IMAGE: BIENVENUE]         │
│                             │
├─────────────────────────────┤
│                             │
│  🎉 Bienvenue sur Kazaria!  │
│                             │
│  Découvrez nos meilleures   │
│  offres du moment.          │
│  Profitez de réductions     │
│  exceptionnelles !          │
│                             │
│  ┌─────────┐ ┌───────────┐ │
│  │ Fermer  │ │   Voir    │ │
│  └─────────┘ └───────────┘ │
│                             │
└─────────────────────────────┘
```

---

## 📍 OÙ AJOUTER LE CODE ?

### **Fichiers à vérifier**

Cherchez votre écran d'accueil :
```bash
find lib/screens -name "*home*"
```

Probablement :
- `lib/screens/home_screen.dart`
- `lib/screens/main_screen.dart`
- `lib/screens/dashboard_screen.dart`

---

## 💡 ASTUCES JUMIA

### **1. Timing**
```dart
// Jumia affiche après 1-2 secondes
await Future.delayed(const Duration(seconds: 2));
```

### **2. Ne pas être intrusif**
```dart
// Afficher seulement 1 popup par session
// (déjà géré par PopupManagerService)
```

### **3. Images de qualité**
- Utilisez des vraies images de promotion
- Taille : 600x400 pixels minimum
- Format : JPG ou PNG

---

## 📊 EXEMPLES DE POPUPS JUMIA

### **Vente Flash**
```php
Banner::create([
    'title' => '⚡ VENTE FLASH',
    'description' => 'Seulement 3 heures ! Jusqu\'à -60%',
    'image' => 'url-image-countdown',
    'type' => 'popup',
    'action_type' => 'screen',
    'action_data' => ['screen' => 'flash_sale'],
    'display_frequency' => 'always',
    'priority' => 100,
]);
```

### **Livraison Gratuite**
```php
Banner::create([
    'title' => '🚚 Livraison GRATUITE',
    'description' => 'Sur toutes les commandes aujourd\'hui',
    'image' => 'url-image-livraison',
    'type' => 'popup',
    'display_frequency' => 'daily',
]);
```

### **Nouveau dans votre ville**
```php
Banner::create([
    'title' => '📍 Kazaria à Abidjan',
    'description' => 'Livraison rapide dans votre ville !',
    'image' => 'url-image-ville',
    'type' => 'popup',
    'display_frequency' => 'once',
    'target_audience' => 'new_users',
]);
```

---

## ✅ CHECKLIST

- [x] Backend créé (Banner model + controller)
- [x] Migration exécutée
- [x] Routes API ajoutées
- [x] Services Flutter créés
- [x] Widget popup créé
- [x] Popup de test créé
- [ ] Code ajouté dans HomeScreen (à faire)
- [ ] App relancée
- [ ] Popup testé

---

## 🎯 ACTION IMMÉDIATE

### **Ajoutez ces 3 lignes dans votre HomeScreen :**

```dart
import '../services/popup_manager_service.dart';

WidgetsBinding.instance.addPostFrameCallback((_) {
  PopupManagerService().checkAndShowPopups(context);
});
```

**Puis faites un Hot Restart (R) et le popup apparaîtra ! 🎨**

---

**Consultez** `GUIDE_POPUPS_COMME_JUMIA.md` pour tous les détails ! 📚

