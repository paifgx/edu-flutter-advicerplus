# advicer_plus — Tag 3 Referenz-Lösung

Clean-Architecture-Refactor der Tag-2-App. Funktional gleich, im Code
vollständig nach Schichten getrennt.

## Stack

- `flutter_bloc` für State Management (BLoC)
- `equatable` für Wertgleichheit von States, Events und Entities
- `get_it` als Composition Root
- `fpdart` für `Either<Failure, Success>`

## Schichten-Layout (Layer-first)

```
lib/
├── core/                     ← querschnittlich (Theme, Logging)
│   ├── observer/
│   │   └── app_bloc_observer.dart
│   └── theme/
│       └── app_theme.dart
├── domain/                   ← reiner Dart-Code, keine Flutter-Imports
│   ├── entities/
│   ├── failures/
│   ├── repositories/         ← abstract classes (Verträge)
│   └── usecases/
├── infrastructure/           ← implementiert Domain-Verträge
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── application/              ← Presentation (Widgets + State-Container)
│   ├── advicer_plus_app.dart
│   ├── advicer_shell.dart
│   ├── theme/
│   │   ├── theme_bloc.dart
│   │   └── theme_event.dart
│   ├── widgets/              ← geteilte UI-Bausteine
│   └── pages/
│       ├── home/             ← BLoC (Hauptfeature)
│       │   ├── home_screen.dart
│       │   └── bloc/
│       ├── library/          ← BLoC (Suche)
│       │   ├── library_screen.dart
│       │   └── bloc/
│       └── detail/           ← BLoC (related advices)
│           ├── detail_screen.dart
│           └── bloc/
├── injection.dart            ← Composition Root
└── main.dart
```

### Warum Layer-first?

Die Codebasis ist klein (drei Pages), die Schichten-Regeln (Domain
ohne Flutter-Imports, Repos via Interface) sind beim Lernen wichtiger
als die Feature-Trennung. Layer-first macht Verstöße gegen die
Dependency Rule auf einen Blick sichtbar: ein `grep package:flutter
lib/domain/` reicht als Layer-Lint.

Sobald `features/` mehr als ~5 Bereiche hätte, wäre ein Wechsel auf
Feature-first das nächste sinnvolle Refactoring.

## Dependency-Fluss

```
                     ┌──────────────────┐
                     │   application    │
                     │ (Widgets, BLoCs) │
                     └────────┬─────────┘
                              │  kennt
                              ▼
                     ┌──────────────────┐
                     │      domain      │
                     │ Entities, UCs,   │
                     │ Repo-Interfaces, │
                     │ Failures         │
                     └────────▲─────────┘
                              │  implementiert
                              │
                     ┌────────┴─────────┐
                     │  infrastructure  │
                     │ Repo-Impls, DS,  │
                     │ Models           │
                     └──────────────────┘
```

Pfeile zeigen Abhängigkeiten — alles zeigt nach innen zur Domain.
Die Domain kennt **niemanden** außer sich selbst. Verifizierbar:

```bash
grep -r "package:flutter" lib/domain/   # leer
grep -r "package:http"   lib/domain/    # leer
```

## State-Container

| Feature | Container | Begründung |
|---------|-----------|------------|
| Zufälligen Advice laden + Verlauf | **AdviceBloc** | Klares Event (`AdviceRequested`), nachvollziehbar im BlocObserver, Loading→Loaded/Error-Maschine als sealed States |
| Bibliothek mit Suche | **LibraryBloc** | Events `LibraryLoadAllRequested` / `LibraryQueryChanged`, Observer-Logging konsistent |
| Verwandte Advices im Detail | **DetailBloc** | Event `DetailRelatedLoadRequested`, neuer Bloc-Scope bei `pushReplacement` |
| Theme-Mode (App-weit) | **ThemeBloc** | Events `ThemeCycled` / `ThemeModeChanged`, Singleton-Scope |

Alle Features nutzen klassische BLoCs mit Events. Die
Begründungen leben als Doc-Kommentar an den jeweiligen Klassen.

## Failure-Hierarchie

```
Failure (sealed, Equatable)
├── ServerFailure       — simulierte Datenquelle nicht erreichbar
├── CacheFailure        — lokaler Cache fehlerhaft
├── NotFoundFailure     — z. B. keine related advices
└── UnexpectedFailure   — Catch-All für Nicht-Exception-Würfe
```

Die UI im Home-Screen rendert pro Failure-Subtyp ein eigenes Icon
und einen eigenen Headline-Text (Stretch Goal aus dem Aufgabenblatt:
"failure-spezifische UI-Reaktion").

## Service Locator

`injection.dart` ist die einzige Stelle, an der `get_it` direkt
aufgerufen wird. In den Widgets passiert das nur in
`BlocProvider(create: (_) => sl<XYZ>())` — nicht innerhalb von BLoCs,
UseCases oder Repositories. Konstruktor-Injektion überall sonst.

| Typ | Registrierung | Warum |
|-----|---------------|-------|
| BLoCs (page-scoped) | `registerFactory` | Frische Instanz pro Page |
| `ThemeBloc` | `registerLazySingleton` | App-Lifetime, ein einziger Modus |
| UseCases | `registerLazySingleton` | Stateless |
| `AdviceRepository` (Interface) | `registerLazySingleton<AdviceRepository>` | Domain bekommt nie die Impl |
| `AdviceLocalDataSource` (Interface) | `registerLazySingleton<AdviceLocalDataSource>` | Austauschbar gegen Remote-DS |

## Stretch Goals (umgesetzt)

- **BlocObserver** in `core/observer/` mit Logging für jeden Event und State-Übergang.
- **Failure-spezifische UI**: Home-Error-Panel mappt Subtypen auf Icon + Headline.
- **`buildWhen` / `listenWhen`**: Lade-Button rebuildet nur bei Loading-Übergang, Verlaufsliste rebuildet nur bei `recent`-Änderung, SnackBar feuert nur beim Übergang in den Error-State.
- **Architektur-Skizze**: das ASCII-Diagramm oben.

## Was am nächsten Tag (Tag 4) wechselt

Beim Wechsel von der lokalen DataSource auf einen echten HTTP-Endpoint
müssen genau **zwei** Dateien angefasst werden:

1. `infrastructure/datasources/advice_local_data_source.dart` →
   ersetzen durch `advice_remote_data_source.dart` mit `http.Client`.
2. `injection.dart` → Registrierung umstellen, ggf. `http.Client`
   selbst registrieren.

Domain, Repositories, BLoCs, Widgets, Tests bleiben unverändert.
Genau das ist der Mehrwert der Schichten-Trennung.

## Befehle

```bash
flutter pub get
flutter analyze
flutter run
```
