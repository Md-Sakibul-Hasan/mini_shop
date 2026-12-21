# Mini Shop

A Flutter shopping app that loads products from [DummyJSON](https://dummyjson.com).
It includes product browsing, search, category filtering, pagination, product
details, a persistent cart, a demo checkout flow, and light/dark themes.

## Screenshots

| Home (light) | Home (dark) |
| --- | --- |
| <img src="docs/screenshots/home_page_light.jpeg" alt="Home page in light theme" width="320"> | <img src="docs/screenshots/home_page_dark.jpeg" alt="Home page in dark theme" width="320"> |

| Product details | My cart |
| --- | --- |
| <img src="docs/screenshots/product_details.jpeg" alt="Product details screen" width="320"> | <img src="docs/screenshots/my_cart.jpeg" alt="Cart with items" width="320"> |

| Checkout | Order success |
| --- | --- |
| <img src="docs/screenshots/place_order.jpeg" alt="Checkout summary and place order button" width="320"> | <img src="docs/screenshots/order_success.jpeg" alt="Order success screen" width="320"> |

| Empty cart | Empty search |
| --- | --- |
| <img src="docs/screenshots/cart_empty_state.jpeg" alt="Empty cart state" width="320"> | <img src="docs/screenshots/search_empty_state.jpeg" alt="Empty search state" width="320"> |

## Screen recording

[Watch the demo recording (MP4)](docs/demo.mp4)

## Flutter version

- Flutter **3.44.8** (stable)
- Dart **3.12.2**

These versions match the constraints in `pubspec.yaml` (`sdk: ^3.12.2`,
`flutter: ">=3.44.8"`). Using an older Flutter/Dart version will fail dependency
resolution.

## How to run

No additional setup, API keys, or local configuration are required. The app uses
the public DummyJSON API by default and persists cart/theme data with
`shared_preferences`.

```bash
flutter pub get
flutter run
```

`flutter run` needs a connected Android or iOS device/emulator. This repository
only contains the `android/` and `ios/` platform folders, so web and desktop
targets are not configured.

Useful commands:

```bash
flutter analyze   # static analysis
flutter test      # run tests
```

To point the app at a different API host:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

## State management

The project uses **GetX** (`get: ^4.7.3`).

GetX was chosen because it covers the three needs of this app in one lightweight
package:

- **Reactive state**: `Rx` observables (`RxList`, `RxBool`, `RxnString`, etc.) and
  `Obx` widgets keep the UI in sync with controllers without extra boilerplate.
- **Dependency injection**: route-level `Bindings` create controllers and shared
  services (`InitialBinding`, `HomeBinding`, `CartBinding`, etc.), and `Get.find`
  provides access across screens. The cart and theme controllers are registered
  as permanent so their state survives navigation.
- **Routing**: `GetMaterialApp` with named routes, route bindings, and transitions
  keeps navigation centralized in `lib/app/routes/`.

It also avoids the code generation and larger setup of alternatives such as
Riverpod or Bloc for an app of this size.

## Folder structure

```text
lib/
  main.dart                     App entry point; initializes storage and theme
  app/
    app.dart                    MaterialApp configuration
    bindings/initial_binding.dart
    routes/                     Named routes and page definitions
  core/
    constants/                  App constants and API base URL
    network/                    Dio client, API exceptions, connectivity service
    theme/                      Light/dark themes and theme controller
    utils/                      Formatting and helper utilities
    widgets/                    Shared widgets (cards, states, images, shimmer)
  data/
    models/                     Product, category, and response models
    providers/                  API and local storage providers
    repositories/               Product repository abstraction
  modules/
    home/                       Product listing, search, categories, pagination
    product_details/            Product details and image gallery
    cart/                       Cart controller, storage, model, and UI
    checkout/                   Checkout summary and order success screen
test/
  widget_test.dart              Home screen widget test with a fake repository
  models/                       Model parsing unit tests
  cart/                         Cart total and persistence unit tests
docs/
  screenshots/                  App screenshots referenced in this README
  demo.mp4                      Short screen recording of the app
```

Each feature module follows the same layout: `bindings/`, `controllers/`,
`views/`, and optionally `models/`, `services/`, or `widgets/`.

## Incomplete / known limitations

- **Checkout is a demo.** Placing an order only clears the cart and shows a
  success screen. There is no payment integration, order API, address form, or
  order history.
- **No authentication or user accounts.** All data is anonymous and local.
- **No offline product cache.** The app detects connectivity and offers retries,
  but products require a network connection.
- **Test coverage is limited.** Unit tests cover model parsing and cart totals,
  and one widget test covers the home screen. There are no network, checkout, or
  full end-to-end tests.
- **Only Android and iOS are configured.** Web and desktop platform folders are
  absent.
- **Search and category filtering depend on DummyJSON's API behavior** and there
  is no advanced filtering (price range, sorting, etc.).
- **No localization or accessibility audit** has been performed.
