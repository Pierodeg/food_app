# 🥗 Food App — Documentazione del Progetto

## Descrizione
App Flutter multipiattaforma (Android, iOS, Web) per gestire gli alimenti in casa,
creare ricette personalizzate e organizzare la lista della spesa.

---

## 🛠 Stack Tecnologico

| Componente | Tecnologia |
|---|---|
| Frontend | Flutter 3.29.2 |
| State Management | Riverpod 2.x |
| Backend / Database | Firebase (Firestore) |
| Autenticazione | Firebase Auth |
| Dati nutrizionali | Open Food Facts API (gratuita) |
| Piattaforme | Android, iOS, Web |

---

## 📱 Sezioni dell'App

### 1. 🥦 Dispensa
- Visualizza tutti gli alimenti presenti in casa
- Aggiungi alimenti manualmente o tramite scansione barcode
- Dati nutrizionali automatici da Open Food Facts API
- Suggerimenti di abbinamento con altri alimenti in dispensa
- Filtro per categoria (Carne, Verdure, Cereali, ecc.)

### 2. 👨‍🍳 Ricette
- Crea ricette selezionando ingredienti dalla dispensa
- Aggiungi ingredienti extra non presenti in dispensa
- Calcolo automatico valori nutrizionali totali
- Salva, modifica ed elimina ricette
- Tag per categorizzare (es. alto-proteico, veloce, vegetariano)
- Tempo di preparazione e numero di porzioni

### 3. 🛒 Lista della Spesa
- Aggiungi articoli da comprare
- Spunta articoli acquistati → si aggiungono automaticamente alla dispensa
- Organizzazione per categoria
- Svuota articoli spuntati con un tap

---

## 🗂 Struttura del Progetto

```
lib/
├── main.dart
├── firebase_options.dart          ← generato da FlutterFire CLI
├── core/
│   ├── constants/
│   │   └── app_constants.dart     ← costanti globali
│   ├── theme/
│   │   └── app_theme.dart         ← colori e stile
│   └── utils/
│       └── nutrition_calculator.dart ← calcolo valori nutrizionali
│
├── data/
│   ├── models/
│   │   ├── food_item.dart         ← modello alimento + nutrienti
│   │   ├── recipe.dart            ← modello ricetta + ingredienti
│   │   └── shopping_item.dart     ← modello lista spesa
│   ├── repositories/
│   │   ├── pantry_repository.dart    ← CRUD dispensa + suggerimenti
│   │   ├── recipe_repository.dart    ← CRUD ricette
│   │   └── shopping_repository.dart  ← CRUD lista spesa
│   └── services/
│       ├── firebase_service.dart         ← accesso Firestore e Auth
│       └── open_food_facts_service.dart  ← API dati nutrizionali
│
├── presentation/
│   ├── auth/
│   │   ├── login_screen.dart      ← schermata login
│   │   └── register_screen.dart   ← schermata registrazione
│   ├── pantry/
│   │   ├── pantry_screen.dart     ← lista dispensa
│   │   └── add_food_screen.dart   ← aggiungi alimento
│   ├── recipes/
│   │   ├── recipes_screen.dart    ← lista ricette
│   │   └── create_recipe_screen.dart ← crea/modifica ricetta
│   ├── shopping/
│   │   └── shopping_screen.dart   ← lista della spesa
│   └── widgets/
│       └── bottom_nav_bar.dart    ← navigazione principale
│
└── providers/
    ├── auth_provider.dart         ← stato autenticazione
    ├── pantry_provider.dart       ← stato dispensa
    ├── recipe_provider.dart       ← stato ricette
    └── shopping_provider.dart     ← stato lista spesa
```

---

## 🗃 Struttura Database Firestore

```
users/
└── {userId}/
    ├── pantry/
    │   └── {foodId}/
    │       ├── name, quantity, unit, category
    │       ├── nutrients: { calories, proteins, carbs, fats, fiber }
    │       ├── barcode, expiryDate, addedAt
    │
    ├── recipes/
    │   └── {recipeId}/
    │       ├── name, description, prepTime, servings
    │       ├── ingredients: [{ foodName, quantity, unit }]
    │       ├── steps: ["Step 1...", "Step 2..."]
    │       ├── totalNutrients: { calories, proteins, carbs, fats, fiber }
    │       ├── tags: ["alto-proteico", "veloce"]
    │       └── createdAt
    │
    └── shoppingList/
        └── {itemId}/
            ├── name, quantity, unit, category
            ├── checked (bool)
            └── addedAt
```

---

## 🔄 Flussi Principali

### Aggiunta alimento alla dispensa
```
Utente cerca alimento (nome o barcode)
       ↓
Open Food Facts API → dati nutrizionali
       ↓
Utente conferma quantità e categoria
       ↓
Salvataggio in Firestore (pantry/)
       ↓
Dispensa aggiornata in tempo reale
```

### Creazione ricetta
```
Utente seleziona ingredienti dalla dispensa
       ↓
Aggiunge quantità per ogni ingrediente
       ↓
App calcola automaticamente i valori nutrizionali
       ↓
Utente aggiunge nome, descrizione, steps
       ↓
Salvataggio in Firestore (recipes/)
```

### Lista della spesa → Dispensa
```
Utente aggiunge articoli alla lista
       ↓
Va a fare la spesa e spunta gli articoli
       ↓
Articolo spuntato → aggiunto automaticamente alla dispensa
       ↓
Utente svuota gli articoli spuntati
```

---

## 💰 Costi Stimati

| Fase | Costo mensile |
|---|---|
| Sviluppo e test | €0 |
| Lancio (0-100 utenti) | €0 |
| Crescita (100-1.000 utenti) | €5 - €20 |
| Scala (1.000-10.000 utenti) | €20 - €100 |

**Costi una tantum:**
- Apple Developer Account: €99/anno
- Google Play Developer: €25 una volta sola

---

## 📦 Dipendenze principali (pubspec.yaml)

```yaml
flutter_riverpod: ^2.5.1       # State management
firebase_core: ^2.27.1         # Firebase core
firebase_auth: ^4.17.9         # Autenticazione
cloud_firestore: ^4.15.9       # Database
go_router: ^13.2.0             # Navigazione
http: ^1.2.1                   # Chiamate API
uuid: ^4.3.3                   # ID univoci
flutter_barcode_scanner: ^2.0.0 # Scansione barcode
cached_network_image: ^3.3.1   # Immagini cache
```

---

## 🔒 Regole di Sicurezza Firestore

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }
  }
}
```

---

## 🚀 Roadmap di Sviluppo

- [x] Setup progetto Flutter
- [x] Configurazione Firebase
- [x] Modelli dati (FoodItem, Recipe, ShoppingItem)
- [x] Services (Firebase, OpenFoodFacts)
- [x] Repository (Pantry, Recipe, Shopping)
- [ ] Provider Riverpod
- [ ] Autenticazione (Login / Registrazione)
- [ ] Schermata Dispensa
- [ ] Schermata Ricette
- [ ] Lista della Spesa
- [ ] UI/UX finale
- [ ] Test e bug fix
- [ ] Pubblicazione App Store / Play Store

---

## 📝 Regole di Sviluppo

- Usa sempre **Riverpod** per lo state management
- Commenta il codice in **italiano**
- Segui la struttura cartelle esistente
- Ogni schermata ha il suo provider dedicato
- I Repository gestiscono tutta la logica dati
- Le schermate sono solo UI — nessuna logica di business
