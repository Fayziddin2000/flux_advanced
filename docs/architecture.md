# Architecture

`flux_advanced` is a multi-feature Flutter sample built on Clean Architecture with three layers: **Domain → Data → Presentation**, plus a thin `core` for cross-cutting concerns.

It extends [flux_starter](https://github.com/Fayziddin2000/flux_starter) with auth, an offline cache for products, a persistent cart, three languages, and runtime theme/locale switching.

## Layer responsibilities

### Domain (`lib/domain/`)

Pure Dart. No Flutter, no Dio, no JSON.

- **Entities** — immutable, `Equatable`-based value objects.
- **Repository interfaces** — abstract classes implemented by the data layer.
- **Use cases** — `UseCase<ReturnType, Params>` callables. One per intent. Compose multiple repositories where needed.

### Data (`lib/features/data/`)

Implements repository interfaces from the domain layer.

- **Remote sources** (`data_sources/remote/`) — Retrofit-annotated abstract classes; codegen produces `*.g.dart`.
- **Local sources** (`data_sources/local/`) — sqflite DAOs (`ProductsDao`, `CartDao`).
- **Models (DTOs)** — `@JsonSerializable`. Each model has a `toEntity()` that strips wire-format concerns.
- **Repository implementations** — call API services through `safeApiCall`, fall back to DAOs when offline.

### Presentation (`lib/features/presentation/`)

- **BLoCs / Cubits** — own UI state. Receive events, dispatch use cases, emit states.
- **Screens** — wrap a `BlocProvider` and a stateless or stateful view.
- **Widgets** — reusable, presentation-only.

## Cross-cutting (`lib/core/`)

| Folder | Purpose |
|---|---|
| `di/` | GetIt registrations (single `injection_container.dart`) |
| `network/` | `DioClient`, three interceptors (`AuthInterceptor`, `SessionInterceptor`, `LanguageInterceptor`), `safeApiCall` |
| `database/` | `AppDatabase` — single sqflite database; tables created in `onCreate` |
| `services/` | Long-lived services (`TokenService`, `ConnectivityService`, `LanguageService`) |
| `resources/` | `DataState<T>` sealed class |
| `usecase/` | `UseCase<T, P>` base + `NoParams` |
| `error/` | Domain-side `Failure` types (use them when mapping) |
| `constants/` | `ApiConstants` |
| `utils/` | `Debouncer` (used by `SearchBloc`) |

## Auth lifecycle

```
App start
  ↓
SplashScreen.initState → AuthBloc.add(AuthStarted)
  ↓
AuthBloc reads TokenService.isAuthenticated
  ├── No   → emit unauthenticated → router replaces with PhoneInputRoute
  └── Yes  → call GetCurrentUserUseCase
                ├── 200 → emit authenticated(user) → router replaces with HomeRoute
                └── 401 → SessionInterceptor clears token → AuthBloc.add(AuthSessionExpired)
                          → emit unauthenticated → router replaces with PhoneInputRoute
```

The `AuthBloc` subscribes to `SessionInterceptor.onSessionExpired` once on construction. Any 401 anywhere in the app triggers the expired flow without coupling individual blocs to refresh logic.

## Offline cache for products

```
ProductsRepository.getProducts(limit, skip)
  ↓
ConnectivityService.isOnline?
  ├── No  → DAO.getAll(limit, skip) → DataSuccess<List<ProductEntity>>
  └── Yes → safeApiCall(api.getProducts) →
              ├── DataSuccess(items) → unawaited DAO.upsertAll(items); return success
              └── DataFailure(...) → return failure (no cache touch)
```

Why fire-and-forget the cache write?
- Failed writes shouldn't fail a successful network call.
- If sqflite is locked or the disk is full, the user still sees data.
- The next successful call will retry the cache write.

## Cart

The cart lives entirely in sqflite. `CartBloc` is a global singleton (registered once in DI) so the cart badge in the bottom nav reflects state from any screen that mutates it.

Schema (one row per product):

```sql
CREATE TABLE cart_items (
  product_id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  thumbnail TEXT NOT NULL,
  unit_price REAL NOT NULL,
  quantity INTEGER NOT NULL,
  added_at INTEGER NOT NULL
)
```

Add-to-cart is "increment if exists, else insert with quantity = 1".

## State management decisions

| Bloc | Lifecycle | Why |
|---|---|---|
| `AuthBloc` | Singleton (DI) | Whole-app state; subscribes to session-expired stream |
| `CartBloc` | Singleton (DI) | Bottom-nav badge needs cart state from any screen |
| `ThemeCubit` / `LocaleCubit` | Singleton (DI) | App-wide |
| `ProductsBloc` | Factory | Per-screen instance — list state shouldn't leak between screens |
| `ProductDetailBloc` | Factory | Per-screen |
| `SearchBloc` | Factory | Per-screen, owns its `Debouncer` |
| `LoginBloc` | Factory | Per-screen, scopes to the auth flow |

## Why `DataState<T>`?

Pattern matching with Dart 3 sealed classes:

```dart
switch (await useCase(params)) {
  case DataSuccess(:final data): // ...
  case DataFailure(:final message, :final code): // ...
}
```

No `Either<Failure, T>`, no extra dependency, no nested `.fold()`.

## Where to extend

- **Add a feature**: domain → data → presentation, register in `injection_container.dart`, run `dart run build_runner build`.
- **Swap the API**: change `ApiConstants.baseUrl`. Models/Retrofit clients will need to match the new shape; repositories then handle the rest.
- **Add a language**: add an ARB file, append to `LocaleCubit.supported`, run `dart run intl_utils:generate`.
- **Add a SQL table**: bump `AppDatabase._version`, add `onUpgrade` migration, create the table in `_onCreate`.
