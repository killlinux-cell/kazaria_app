# 🔍 Guide de Débogage - Panier

## Problème : Les produits ne s'ajoutent pas au panier

### ✅ Corrections Appliquées

#### 1. **CartController.php** - Format de réponse API corrigé

Le contrôleur renvoie maintenant le bon format :

```json
{
  "success": true,
  "cart": {
    "items": [...],
    "subtotal": 0,
    "shipping_cost": 2000,
    "tax": 0,
    "discount": 0,
    "total": 2000
  },
  "promo_code": null,
  "count": 0
}
```

#### 2. **Méthodes ajoutées au CartController**

- ✅ `applyPromoCode()` - Appliquer un code promo
- ✅ `removePromoCode()` - Retirer un code promo

**Codes promo valides :**
- `WELCOME10` → 10% de réduction
- `PROMO20` → 20% de réduction
- `MEGA50` → 50% de réduction

---

## 🧪 Tests à Effectuer

### 1. Vérifier que le serveur Laravel tourne

```bash
cd /Users/israa/Desktop/kazaria_marketplace
php artisan serve
```

Le serveur doit tourner sur `http://localhost:8000`

### 2. Vérifier l'API avec un test manuel

Dans votre terminal :

```bash
# Test 1: Récupérer le panier (doit retourner panier vide)
curl -X GET http://localhost:8000/api/cart \
  -H "Content-Type: application/json"

# Test 2: Ajouter un produit (ID 1, quantité 2)
curl -X POST http://localhost:8000/api/cart/add \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer VOTRE_TOKEN" \
  -d '{"product_id": 1, "quantity": 2}'
```

### 3. Vérifier dans l'application Flutter

#### A. Activer les logs dans ApiService

Ouvrez `lib/services/api_service.dart` et ajoutez des prints :

```dart
Future<Map<String, dynamic>> post(String url, Map<String, dynamic> data) async {
  print('🔵 POST REQUEST: $url');
  print('📦 Data: $data');
  
  final response = await http.post(...);
  
  print('📥 Response Status: ${response.statusCode}');
  print('📄 Response Body: ${response.body}');
  
  // ... rest of code
}
```

#### B. Vérifier le token d'authentification

Le token doit être envoyé avec chaque requête :

```dart
// Dans api_service.dart
final token = await StorageService.getToken();
print('🔑 Token: ${token != null ? "Present" : "Missing"}');
```

---

## 🐛 Problèmes Courants

### 1. **Erreur 401 Unauthorized**

**Cause :** Token manquant ou expiré

**Solution :**
- Se déconnecter et se reconnecter
- Vérifier que le token est bien stocké :
  ```dart
  final token = await StorageService.getToken();
  print('Token: $token');
  ```

### 2. **Erreur 422 Validation Failed**

**Cause :** Données invalides (product_id inexistant ou quantity invalide)

**Solution :**
- Vérifier que le produit existe dans la base de données
- Vérifier que la quantité est entre 1 et 100

### 3. **Erreur de connexion réseau**

**Cause :** Mauvaise URL API

**Solutions :**
- **Émulateur Android** : Utiliser `http://10.0.2.2:8000`
- **Appareil physique** : Utiliser l'IP de votre ordinateur (ex: `http://192.168.1.10:8000`)
- **iOS Simulator** : Utiliser `http://localhost:8000`

### 4. **Panier vide après ajout**

**Cause :** Le panier n'est pas rechargé après l'ajout

**Solution :** Vérifier que `loadCart()` est appelé après `addToCart()` :

```dart
// Dans cart_provider.dart - ligne 87-89
if (response['success']) {
  await loadCart(); // ✅ Recharge le panier
  return {'success': true, 'message': 'Produit ajouté au panier'};
}
```

---

## 📝 Checklist de Débogage

Avant de tester, vérifiez :

- [ ] Le serveur Laravel tourne sur port 8000
- [ ] L'URL API est correcte dans `api_config.dart`
- [ ] L'utilisateur est connecté (token présent)
- [ ] Le produit existe dans la base de données
- [ ] La table `cart_items` existe dans la base de données
- [ ] Les logs sont activés pour voir les requêtes

---

## 🔧 Configuration API pour différents environnements

### Émulateur Android
```dart
static const String baseUrl = 'http://10.0.2.2:8000/api';
```

### Appareil Android physique
```dart
// Trouver l'IP de votre Mac
// Terminal : ifconfig | grep "inet "
static const String baseUrl = 'http://192.168.X.X:8000/api';
```

### iOS Simulator
```dart
static const String baseUrl = 'http://localhost:8000/api';
```

### Appareil iOS physique
```dart
static const String baseUrl = 'http://192.168.X.X:8000/api';
```

---

## 🎯 Prochaines Étapes

1. **Démarrer le serveur Laravel**
   ```bash
   cd /Users/israa/Desktop/kazaria_marketplace
   php artisan serve
   ```

2. **Hot reload Flutter**
   - Appuyer sur `r` dans le terminal

3. **Tester l'ajout au panier**
   - Aller sur une page produit
   - Appuyer sur "Ajouter au panier"
   - Vérifier les logs dans la console
   - Aller dans l'onglet panier

4. **Vérifier dans la base de données**
   ```bash
   php artisan tinker
   >>> \App\Models\CartItem::count()
   ```

---

## 💡 Astuce : Ajouter des Logs Détaillés

Modifiez temporairement `cart_provider.dart` pour voir ce qui se passe :

```dart
Future<Map<String, dynamic>> addToCart({
  required ProductModel product,
  required int quantity,
}) async {
  print('🛒 Tentative d\'ajout au panier');
  print('📦 Produit: ${product.name} (ID: ${product.id})');
  print('🔢 Quantité: $quantity');
  
  try {
    final existingIndex = _items.indexWhere(
      (item) => item.productId == product.id,
    );
    
    print('🔍 Produit déjà dans le panier? ${existingIndex != -1}');

    if (existingIndex != -1) {
      print('➕ Mise à jour de la quantité existante');
      return await updateQuantity(
        _items[existingIndex].id,
        _items[existingIndex].quantity + quantity,
      );
    }

    print('🌐 Appel API addToCart');
    final response = await _cartService.addToCart(
      productId: product.id,
      quantity: quantity,
    );
    
    print('📥 Réponse API: $response');

    if (response['success']) {
      print('✅ Succès! Rechargement du panier...');
      await loadCart();
      return {'success': true, 'message': 'Produit ajouté au panier'};
    } else {
      print('❌ Échec: ${response['message']}');
      return response;
    }
  } catch (e) {
    print('💥 Exception: $e');
    return {'success': false, 'message': e.toString()};
  }
}
```

---

## 🚀 Test Final

Une fois tout configuré, testez ce scénario complet :

1. Se connecter avec un compte
2. Aller sur la page d'accueil
3. Cliquer sur un produit
4. Ajouter au panier (quantité 2)
5. Vérifier le badge du panier (doit montrer 2)
6. Aller dans l'onglet panier
7. Vérifier que le produit apparaît avec quantité 2
8. Modifier la quantité à 3
9. Vérifier que le total se met à jour
10. Swiper pour supprimer
11. Vérifier que le panier est vide

**Si tout fonctionne :** 🎉 Le panier est opérationnel !

**Si ça ne fonctionne pas :** Consulter les logs et vérifier la checklist ci-dessus.

