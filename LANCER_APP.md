# 🚀 COMMENT LANCER L'APPLICATION

**Date** : 22 octobre 2025

---

## ⚡ SOLUTION RAPIDE - Erreurs lignes 5 et 51

Les erreurs aux lignes **5** et **51** de `main.dart` sont **NORMALES** :

```dart
Ligne 5  : import 'package:flutter_gen/gen_l10n/app_localizations.dart';
Ligne 51 : AppLocalizations.delegate,
```

**Ces fichiers seront générés AUTOMATIQUEMENT lors du lancement !**

---

## 🎯 LANCER L'APPLICATION MAINTENANT

### **Option 1 : Lancer directement** ✅ RECOMMANDÉ

```bash
cd /Users/israa/Desktop/kazaria_marketplace_v2/kazaria_app
flutter run
```

**Les fichiers manquants seront créés automatiquement !**

---

### **Option 2 : Avec nettoyage complet**

Si vous avez des problèmes :

```bash
cd /Users/israa/Desktop/kazaria_marketplace_v2/kazaria_app

# Nettoyer
flutter clean

# Réinstaller les dépendances
flutter pub get

# Lancer
flutter run
```

---

### **Option 3 : Sur un device spécifique**

```bash
# Voir les devices disponibles
flutter devices

# Lancer sur un device spécifique
flutter run -d <device-id>

# Exemples :
flutter run -d chrome           # Navigateur Chrome
flutter run -d macos            # Application macOS
flutter run -d emulator-5554    # Émulateur Android
```

---

## ⚙️ CE QUI VA SE PASSER

Quand vous lancez `flutter run` :

1. ✅ Flutter lit `l10n.yaml`
2. ✅ Flutter lit les fichiers `.arb` dans `lib/l10n/`
3. ✅ Flutter génère automatiquement :
   - `.dart_tool/flutter_gen/gen_l10n/app_localizations.dart`
   - `.dart_tool/flutter_gen/gen_l10n/app_localizations_fr.dart`
   - `.dart_tool/flutter_gen/gen_l10n/app_localizations_en.dart`
4. ✅ Les erreurs lignes 5 et 51 disparaissent
5. ✅ L'application démarre

---

## 🔄 PENDANT L'EXÉCUTION

Une fois l'app lancée, dans le terminal vous pouvez :

- **`r`** - Hot reload (recharger les changements mineurs)
- **`R`** - Hot RESTART (⚠️ **REQUIS pour les providers**)
- **`q`** - Quitter l'application
- **`h`** - Aide

**⚠️ IMPORTANT** : Faites un **Hot Restart (R)** après le premier lancement pour charger les providers correctement !

---

## ✅ VÉRIFICATION

Après le lancement, les fichiers devraient exister :

```bash
ls .dart_tool/flutter_gen/gen_l10n/

# Vous devriez voir :
# app_localizations.dart
# app_localizations_en.dart
# app_localizations_fr.dart
```

---

## 🎯 CHECKLIST DE LANCEMENT

- [ ] Naviguer vers le dossier : `cd kazaria_app`
- [ ] Lancer l'app : `flutter run`
- [ ] Attendre la génération des fichiers
- [ ] Une fois lancée, faire **Hot Restart (R)**
- [ ] Tester le changement de langue
- [ ] Tester le système d'avis

---

## 📱 DEVICES RECOMMANDÉS

### **Pour développement rapide :**
- Chrome (navigateur web)
- Émulateur Android
- Simulateur iOS

### **Pour tests réels :**
- Smartphone Android physique (USB debugging activé)
- iPhone physique (avec certificat de développement)

---

## ⚠️ PROBLÈMES COURANTS

### **Erreur : "No devices found"**

```bash
# Lancer un émulateur Android
flutter emulators
flutter emulators --launch <emulator-id>

# Ou utiliser Chrome
flutter run -d chrome
```

### **Erreur persiste après flutter run**

```bash
# Dans le terminal flutter run, appuyez sur :
R   # Hot RESTART (pas 'r')
```

### **App se ferme au démarrage**

Vérifiez les logs dans le terminal pour voir l'erreur exacte.

---

## 🎉 C'EST TOUT !

**Lancez simplement :**
```bash
flutter run
```

**Et faites un Hot Restart (R) une fois l'app lancée.**

---

**Tout est maintenant configuré et prêt ! 🚀**

