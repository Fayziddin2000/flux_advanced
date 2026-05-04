# flux_advanced

[![Flutter](https://img.shields.io/badge/Flutter-3.41+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11+-0175C2?logo=dart)](https://dart.dev)
[![CI](https://github.com/Fayziddin2000/flux_advanced/actions/workflows/ci.yml/badge.svg)](https://github.com/Fayziddin2000/flux_advanced/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Production-grade Flutter sample app showcasing **Clean Architecture** with auth flow, **offline cache**, cart persistence, multi-language support, and theme switching. Built on the same patterns as [flux_starter](https://github.com/Fayziddin2000/flux_starter) but with the full set of features you'd ship in a real app.

## What this demonstrates

| Concern | How it's solved |
|---|---|
| Auth flow | Phone → OTP → token. Demo backend [dummyjson.com/auth/login](https://dummyjson.com/docs/auth) with a fixed account behind the scenes. |
| Session management | `SessionInterceptor` clears the token on 401 and broadcasts a stream that `AuthBloc` listens to — no race-conditioned refresh loops. |
| Offline cache | `sqflite` `products_cache` table + `ConnectivityService`. `ProductsRepository` returns cached data when offline, refreshes when online. |
| Cart persistence | sqflite `cart_items` table. Survives app restart. |
| i18n | English / O'zbek / Русский via `intl_utils`. Switchable from Profile. |
| Theme | System / Light / Dark switchable from Profile, persisted via `SharedPreferences`. |
| Search | Debounced search bloc with stale-result guard. |
| Pagination | Scroll-driven `ProductsLoadMoreRequested` event. |
| Routing | `auto_route` v11 nested routes with bottom-tab `AutoTabsScaffold`. |

## Screenshots

**Auth flow → shop → cart**

<p align="center">
  <img src="docs/screenshots/login.png" width="200" alt="Phone login" />
  <img src="docs/screenshots/otp.png" width="200" alt="OTP verify" />
  <img src="docs/screenshots/products.png" width="200" alt="Products list" />
  <img src="docs/screenshots/detail.png" width="200" alt="Product detail" />
</p>

**Cart + theme switching**

<p align="center">
  <img src="docs/screenshots/cart.png" width="200" alt="Cart" />
  <img src="docs/screenshots/profile-light.png" width="200" alt="Profile (light)" />
  <img src="docs/screenshots/profile-dark.png" width="200" alt="Profile (dark)" />
</p>

## Architecture

```mermaid
flowchart LR
  subgraph Presentation
    UI --> BLoC
  end
  subgraph Domain
    BLoC --> UC[UseCase]
    UC --> RI[Repository interface]
  end
  subgraph Data
    RI -.implements.-> Impl[RepositoryImpl]
    Impl --> Remote[Retrofit API]
    Impl --> Local[(sqflite DAO)]
    Impl --> Conn[ConnectivityService]
  end
  Remote --> Net[(dummyjson.com)]
```

**Repository decision tree** (offline cache):

```
getProducts(...)
├── ConnectivityService.isOnline?
│    ├── No → return DAO.getAll(...) wrapped in DataSuccess
│    └── Yes →
│         ├── safeApiCall(api.getProducts())
│         ├── If success → unawaited DAO.upsertAll() then return
│         └── If failure → return DataFailure
```

See [docs/architecture.md](docs/architecture.md) for the long-form version.

## Stack

- `flutter_bloc` 9 — BLoC + Cubit
- `get_it` 9 — service locator
- `dio` + `retrofit` — HTTP client + typed APIs
- `auto_route` 11 — typed routing with nested bottom tabs
- `sqflite` — offline cache + cart store
- `flutter_secure_storage` — Keychain / EncryptedSharedPreferences for tokens
- `connectivity_plus` — online/offline detection
- `intl_utils` — i18n (en, uz, ru)
- `talker_flutter` + `talker_dio_logger` — debug logging
- `pin_code_fields` 9 — OTP input

## Quick start

```bash
git clone https://github.com/Fayziddin2000/flux_advanced.git
cd flux_advanced
flutter pub get
dart run intl_utils:generate
dart run build_runner build
flutter run
```

**Demo credentials:** any phone number + any 4-digit code. The backend swaps your OTP for a real `emilys` / `emilyspass` token on dummyjson.

## Project layout

```
lib/
├── app/                # Theme, locale cubits, AppShell
├── config/router/      # auto_route config + generated routes
├── core/
│   ├── di/             # GetIt registrations
│   ├── network/        # DioClient, interceptors, safeApiCall
│   ├── database/       # sqflite AppDatabase
│   ├── services/       # TokenService, ConnectivityService, LanguageService
│   ├── resources/      # DataState<T>
│   └── usecase/        # UseCase<T, P> base class
├── domain/
│   ├── entities/       # auth/, products/, cart/
│   ├── repositories/   # interfaces
│   └── usecases/       # auth/, products/, cart/
├── features/
│   ├── data/
│   │   ├── data_sources/{remote,local}/
│   │   ├── models/
│   │   └── repositories/
│   └── presentation/
│       ├── bloc/{auth,login,products,product_detail,search,cart}/
│       ├── screens/
│       └── widgets/
└── l10n/               # intl_en.arb, intl_uz.arb, intl_ru.arb
```

## The session-expiry pattern

Most apps tangle 401-refresh logic into the auth interceptor and end up with a race condition where two parallel failed requests both try to refresh. `flux_advanced` keeps it simple:

1. `AuthInterceptor` only adds `Authorization: Bearer <token>`.
2. `SessionInterceptor` watches every response. On 401 it clears the token and emits a `void` to a broadcast stream.
3. `AuthBloc` subscribes to that stream once at startup and dispatches `AuthSessionExpired` to flip its state.
4. The router listens to `AuthBloc` and replaces the stack with `PhoneInputRoute`.

No re-entrant refresh, no shared lock, no double-fire.

## Testing

```bash
flutter test
```

Covers `safeApiCall` mappings, model parsing, repository (online + offline branches with mocked DAO), and BLoC event-to-state.

## License

MIT — see [LICENSE](LICENSE).
