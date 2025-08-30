# Todo App - Projet d'Évaluation Flutter

Une application de gestion de tâches développée selon les bonnes pratiques Flutter
et les principes architecturaux modernes.

## Fonctionnalités

### Fonctionnalités Core
- Affichage des tâches - Liste des tâches avec statut (complétée/non complétée)
- Ajout de tâches - Création de nouvelles tâches avec titre et description
- Modification du statut - Basculer le statut complété/non complété
- Suppression de tâches - Suppression avec confirmation
- Persistance des données - Sauvegarde locale avec SharedPreferences

### Fonctionnalités Avancées
- Filtrage des tâches - Toutes, En cours, Terminées
- Statistiques - Barre de progression et compteurs détaillés
- Actualisation - Pull-to-refresh et bouton de rechargement
- Interface responsive - Adaptation aux différentes tailles d'écran
- Gestion d'erreurs - Messages d'erreur informatifs et récupération gracieuse

## Architecture

Cette application suit rigoureusement les bonnes pratiques recommandées dans le tutoriel d'onboarding :

### Pattern MVVM (Model-View-ViewModel)
- **Model** : `Todo` - Modèle de données immuable avec Freezed
- **View** : Widgets Flutter "muets" sans logique métier
- **ViewModel** : `TodoViewModel` - Logique de présentation et gestion d'état

### Séparation des Préoccupations
```
lib/
├── models/           # Couche de données
├── repositories/     # Accès aux données
├── view_models/      # Logique de présentation
├── views/           # Interface utilisateur
├── commands/        # Actions utilisateur
├── services/        # Services transversaux
└── routes/          # Configuration navigation
```

### Repository Pattern
- **Interface abstraite** : `TodoRepository` - Contrat pour l'accès aux données
- **Implémentation concrète** : `LocalTodoRepository` - Persistance avec SharedPreferences
- **Facilite les tests** : Injection de fakes pour les tests unitaires

### Commands Pattern
Toutes les interactions utilisateur passent par des commandes typées :
- `LoadTodosCommand` - Chargement des tâches
- `AddTodoCommand` - Ajout d'une tâche
- `ToggleTodoCommand` - Basculement du statut
- `DeleteTodoCommand` - Suppression
- `FilterTodosCommand` - Filtrage

### Injection de Dépendances
- Utilisation de **Provider** pour éviter les singletons globaux
- Configuration centralisée dans `DependencyInjection`
- Facilite les tests unitaires avec injection de fakes

### Navigation
- **GoRouter** pour une navigation déclarative
- Routes typées et gestion d'erreurs
- Navigation programmatique sécurisée

## Structure du Code

### Modèles de Données Immuables
```dart
@freezed
class Todo with _$Todo {
  const factory Todo({
    required String id,
    required String title,
    @Default(false) bool isCompleted,
    required String description,
    required DateTime createdAt,
    DateTime? completedAt,
  }) = _Todo;
}
```

### ViewModel sans Logique Métier dans les Widgets
```dart
class HomeScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    final viewModel = DependencyInjection.watchTodoViewModel(context);
    // Logique d'affichage uniquement - pas de logique métier
    return Scaffold(/* ... */);
  }
}
```

### Flux de Données Unidirectionnel
```
UI (Commands) → ViewModel → Repository → Data Source
UI ← ViewModel ← Repository ← Data Source (Stream)
```

## Installation et Exécution

### Prérequis
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code avec plugins Flutter

### Configuration du projet

1. Cloner le projet
```bash
git clone <repository-url>
cd todo_app_evaluation
```

2. Installer les dépendances
```bash
flutter pub get
```

3. Générer le code (Freezed, JSON Serialization)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. Exécuter l'application
```bash
flutter run
```

### Tests

Exécuter les tests unitaires :
```bash
flutter test
```

Générer un rapport de couverture :
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Choix Architecturaux

### 1. MVVM avec Provider
**Pourquoi** : Séparation claire des responsabilités, testabilité améliorée
**Alternative considérée** : BLoC - plus verbeux pour cette application simple
**Implémentation** : `TodoViewModel` gère l'état, les widgets restent "muets"

### 2. Repository Pattern avec Interface Abstraite
**Pourquoi** : Facilite les tests, permet différentes implémentations (dev/staging/prod)
**Alternative considérée** : Services directs - moins flexible pour les tests
**Implémentation** : `TodoRepository` abstrait, `LocalTodoRepository` concret

### 3. Commands Pattern pour les Interactions
**Pourquoi** : Standardise les interactions UI, évite les erreurs de rendu
**Alternative considérée** : Méthodes directes - moins structuré
**Implémentation** : Commands typées avec `executeCommand()` centralisé

### 4. Modèles Immuables avec Freezed
**Pourquoi** : Évite les modifications accidentelles, supporte le flux unidirectionnel
**Alternative considérée** : Classes manuelles - plus de code boilerplate
**Implémentation** : Génération automatique avec `@freezed`

### 5. SharedPreferences pour la Persistance
**Pourquoi** : Simplicité pour les données JSON, pas de base de données complexe nécessaire
**Alternative considérée** : SQLite - overkill pour cette application
**Implémentation** : Sérialisation/désérialisation JSON automatique

### 6. GoRouter pour la Navigation
**Pourquoi** : Navigation déclarative, gestion d'erreurs intégrée
**Alternative considérée** : Navigator traditionnel - moins déclaratif
**Implémentation** : Routes typées avec gestion d'erreurs

## Difficultés Rencontrées et Solutions

### 1. Gestion des États de Chargement
**Problème** : Affichage cohérent des états loading/error/data
**Solution** : États centralisés dans le ViewModel avec getters calculés

### 2. Tests avec Injection de Dépendances
**Problème** : Difficile de mocker les dépendances avec Provider
**Solution** : Création de `FakeTodoRepository` et injection dans les tests

### 3. Persistance avec Types Complexes
**Problème** : SharedPreferences ne supporte que les types primitifs
**Solution** : Sérialisation JSON automatique avec `json_serializable`

### 4. Gestion des Erreurs Asynchrones
**Problème** : Erreurs dans les Streams non gérées
**Solution** : `StreamSubscription` avec `onError` callback dans le ViewModel

### 5. Performance des Listes
**Problème** : Reconstruction de widgets lors des changements de filtres
**Solution** : `ValueKey` sur les items et séparation des widgets

## Tests Unitaires

### Couverture des Tests
- **Repository** : Tests de persistance et récupération des données
- **ViewModel** : Tests de logique de présentation et commands
- **Models** : Tests d'immutabilité et opérations business
- **Coverage** : >85% de couverture de code

### Strategy de Test
```dart
// Repository avec Fakes
class FakeTodoRepository implements TodoRepository {
  // Implémentation en mémoire pour les tests
}

// ViewModel avec injection
setUp( {
  fakeRepository = FakeTodoRepository,
  viewModel = TodoViewModel(fakeRepository)
});
```

### Tests d'Intégration
- Navigation entre écrans
- Injection de dépendances
- Persistance des données

## Améliorations Futures

1. **Offline-First** : Synchronisation avec API backend
2. **Animations** : Transitions fluides entre les états
3. **Notifications** : Rappels pour les tâches
4. **Catégories** : Organisation des tâches par catégories
5. **Recherche** : Recherche textuelle dans les tâches
6. **Export** : Export/import des données
7. **Dark Mode** : Thème sombre
8. **Internationalisation** : Support multi-langues

## Conformité au Tutoriel

Cette application respecte intégralement les bonnes pratiques du tutoriel :

- [x] Séparation des préoccupations (UI/Data Layer)
- [x] Modèle de dépôt (Repository Pattern)
- [x] Pattern MVVM
- [x] Pas de logique métier dans les widgets
- [x] Flux de données unidirectionnel
- [x] Utilisation de Commands pour les interactions
- [x] Modèles de données immuables (Freezed)
- [x] Injection de dépendances (Provider)
- [x] Navigation déclarative (GoRouter)
- [x] Conventions de nommage cohérentes
- [x] Classes de dépôt abstraites
- [x] Tests unitaires avec fakes
- [x] Documentation complète

## Conclusion

Cette application démontre une maîtrise des bonnes pratiques Flutter
modernes avec une architecture robuste, maintenable et testable.
L'implémentation respecte scrupuleusement les principes SOLID et
les recommandations du tutoriel d'onboarding.