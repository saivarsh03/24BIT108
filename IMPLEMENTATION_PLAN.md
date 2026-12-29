# GREENORA — Milestone-Based Implementation Plan

> **Project location:** `Source-Code/GREENORA`  
> **Stack:** Flutter 3.50.3 · Dart 3.14.3 · `material_ui` · `go_router` · `flutter_riverpod` · `shared_preferences` · `intl` · `google_fonts`  
> **Design Theme:** Terracotta (`#C86D51` / `#A85339`), Dusty Peach (`#E8B4A0` / `#F4D9CE`), Warm Cream (`#FBF5EE` / `#F3E9DD`), Muted Plum (`#7D5A6E` / `#EFE6EB`), Dark Cocoa (`#3B261F` / `#6B534B`), White (`#FFFFFF`)  
> **Typography:** `Playfair Display` (display & headings) + `DM Sans` (body, controls & labels)

---

## 1. Architecture Overview

GREENORA follows a feature-first, layered Flutter architecture so UI, state, domain models, and storage remain cleanly decoupled and testable.

```text
Source-Code/GREENORA/lib/
├── main.dart                     # Bootstrap, binding init, ProviderScope
├── app/
│   ├── app.dart                  # MaterialApp.router, theme & router hookup
│   └── router/
│       ├── app_routes.dart       # Route path & name constants
│       ├── app_router.dart       # GoRouter, StatefulShellRoute, redirect guards
│       └── app_shell.dart        # Persistent bottom navigation scaffold
├── core/
│   ├── constants/                # App constants, asset paths, storage keys
│   ├── errors/                   # AppFailure / exception classes
│   ├── extensions/               # BuildContext, DateTime, currency helpers
│   ├── theme/                    # AppColors, AppTheme, text styles
│   ├── utils/                    # Input validators, formatters, debounce
│   └── widgets/                  # Shared UI kit (buttons, cards, pills, images)
├── models/                       # Immutable domain models + JSON serialization
├── services/                     # Storage, catalog, cart, care, nursery map, auth
├── providers/                    # Riverpod providers & AsyncNotifiers/Notifiers
└── features/
    ├── splash/                   # Brand splash + session/onboarding gate
    ├── onboarding/               # 3-step botanical intro flow
    ├── auth/                     # Sign in, Sign up, Guest entry
    ├── home/                     # Greeting, hero banner, categories, featured
    ├── catalog/                  # Search, multi-facet filters, responsive grid
    ├── plant_detail/             # Hero gallery, care guide, pot size, add to cart
    ├── cart/                     # Bag items, promo/delivery summary, mock checkout
    ├── care/                     # Watering/misting schedule, streaks, task log
    ├── favorites/                # Saved plants wishlist & quick add-to-bag
    ├── nurseries/                # Interactive map of local nurseries & pickup spots
    └── profile/                  # Account summary, orders, reminders, preferences
```

---

## 2. Visual & Theme Design Standards

| Token | Hex | Primary Usage |
| :--- | :--- | :--- |
| **Terracotta** | `#C86D51` | Primary CTAs, active chips, accent icons, price highlights |
| **Terracotta Dark** | `#A85339` | Pressed states, high-contrast active nav icons & text links |
| **Dusty Peach** | `#E8B4A0` | Secondary highlights, rating pills, seasonal callout bands |
| **Dusty Peach Light** | `#F4D9CE` | Active bottom-nav indicator, soft icon badges, image placeholders |
| **Warm Cream** | `#FBF5EE` | Global scaffold background, gentle section contrast |
| **Warm Cream Deep** | `#F3E9DD` | Secondary cards, skeleton loaders, segmented controls |
| **Muted Plum** | `#7D5A6E` | Care-tag accents, map pins (pickup points), outlined buttons |
| **Muted Plum Light** | `#EFE6EB` | Status chips, care-tip banners, secondary badges |
| **Dark Cocoa** | `#3B261F` | Headings, body copy, high-contrast labels |
| **Dark Cocoa Soft** | `#6B534B` | Subtitles, metadata, inactive icons, input hints |
| **White** | `#FFFFFF` | Cards, inputs, bottom bar, modal sheets, primary button text |

- **Accessibility targets:** Minimum 4.5:1 contrast for body copy (`Dark Cocoa` on `Warm Cream` / `White`), minimum 48×48 dp touch targets, semantic labels on icons and map markers.
- **Motion:** Subtle 200–320 ms easing transitions (`Hero` transitions from catalog/home cards to plant detail, smooth tab switches, animated favorite heart toggle).

---

## 3. Navigation Blueprint (`go_router`)

### Route Map

| Route Name | Path | Type | Access / Guard | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `splash` | `/splash` | Root | Public | Initializes storage, routes based on onboarding/auth state |
| `onboarding` | `/onboarding` | Root | First launch | 3-slide intro; sets `onboardingCompleted = true` |
| `auth` | `/auth` | Root | Unauthenticated | Sign In / Sign Up / Continue as Guest |
| `home` | `/home` | Shell Tab 0 | Shell | Discovery dashboard |
| `catalog` | `/catalog` | Shell Tab 1 | Shell | Browse, search & filter plants/planters |
| `care` | `/care` | Shell Tab 2 | Shell | Daily care schedule & reminders |
| `favorites` | `/favorites` | Shell Tab 3 | Shell | Saved wishlist items |
| `profile` | `/profile` | Shell Tab 4 | Shell | Account, order history, settings |
| `plantDetail` | `/plant/:id` | Pushed (root) | Fullscreen | Product detail, care metrics, pot selector |
| `cart` | `/cart` | Pushed (root) | Fullscreen | Cart review, delivery/pickup selection, checkout |
| `nurseries` | `/nurseries` | Pushed (root) | Fullscreen | Interactive nursery & store pickup map |
| `orderConfirmation` | `/order/:orderId` | Pushed (root) | Fullscreen | Receipt summary after checkout |

### Navigation Rules
- **`StatefulShellRoute.indexedStack`** preserves scroll position, search queries, and tab state across all 5 bottom navigation tabs.
- **Redirect guard:** On cold launch, `/splash` loads `LocalStorageService`; if onboarding is incomplete → `/onboarding`, else if no active user/guest session → `/auth`, else → `/home`.
- **Deep linking readiness:** `/plant/:id` gracefully handles unknown IDs with a styled "Plant not found" fallback screen and CTA back to `/catalog`.
- **Cart badge:** Persistent floating or app-bar cart icon across Home, Catalog, and Plant Detail showing live item count.

---

## 4. Screen-by-Screen Specification

1. **Splash Screen (`/splash`)** — Centered botanical emblem, `GREENORA` wordmark (`Playfair Display`), animated warm cream fade-in, async initialization hook.
2. **Onboarding Screen (`/onboarding`)** — 3 swipeable cards (Curated Indoor Plants, Guided Care Rituals, Local Terracotta Nurseries), dot indicator, `Skip` and `Get Started` buttons.
3. **Auth Screen (`/auth`)** — Segmented toggle (`Sign In` / `Create Account`), email/password validation, friendly inline error states, mock local session creation, `Continue as Guest` option.
4. **Home Screen (`/home`)** — Greeting + location pill (links to `/nurseries`), search bar shortcut, category chip strip, seasonal featured carousel, "Needs Care Today" mini-card, bestsellers preview, eco-living tip card.
5. **Catalog Screen (`/catalog`)** — Debounced search input, horizontal quick filters (`All`, `Low Light`, `Pet Safe`, `Air Purifying`, `Terracotta Pots`, `Easy Care`), bottom-sheet advanced filter/sort (light level, price range, difficulty, sort order), 2-column responsive grid, empty-search state with reset button.
6. **Plant Detail Screen (`/plant/:id`)** — Expandable image gallery with `Hero` transition, scientific name, rating & price, light/water/humidity/pet-safety metric chips, description, pot size & material selector (updates price dynamically), stock status, sticky bottom bar (`Favorite` toggle + `Add to Cart`).
7. **Care Tracker Screen (`/care`)** — Today's completion progress ring, overdue/upcoming grouped task list (Water, Mist, Fertilize, Rotate), one-tap mark complete with undo snackbar, plant care streak counter, modal sheet to add a custom care reminder.
8. **Favorites Screen (`/favorites`)** — Grid/list of saved plants, quick `Move to Cart` and remove actions, warm illustrated empty state with `Explore Catalog` button.
9. **Cart & Checkout Screen (`/cart`)** — Quantity steppers, remove with undo, delivery vs. local nursery pickup toggle (links to `/nurseries` to choose a pickup spot), promo code field (local validation, e.g. `BLOOM10`), subtotal/shipping/discount breakdown, mock checkout confirmation creating an `OrderSummary`.
10. **Order Confirmation Screen (`/order/:orderId`)** — Animated checkmark, order ID, selected nursery pickup / delivery details, ordered items summary, `Back to Home` CTA.
11. **Nurseries Map Screen (`/nurseries`)** — Interactive map showing GREENORA partner nurseries & pickup points, search/filter by `Open Now` or `Terracotta Studio`, tap pin → draggable bottom card with distance, hours, rating, services, and `Select as Pickup` / `Get Directions` actions.
12. **Profile Screen (`/profile`)** — Avatar & name (or guest upgrade prompt), quick stats (Saved, Orders, Care Streak), recent order history expansion/modal, notification & temperature-unit toggles, shortcut to Partner Nurseries map, sign out & reset local data options.

---

## 5. Domain Models (`lib/models/`)

All models will be immutable Dart classes with `const` constructors, `copyWith`, value equality, `fromJson`, and `toJson`.

| Model | Key Fields |
| :--- | :--- |
| `Plant` | `id`, `name`, `scientificName`, `categoryId`, `price`, `rating`, `reviewCount`, `description`, `imageUrls`, `potOptions`, `care`, `isPetSafe`, `isAirPurifying`, `isFeatured`, `stockCount`, `tags` |
| `PotOption` | `id`, `label` (e.g. `Small 4"`, `Medium 6"`), `material` (Terracotta, Matte Ceramic, Woven Basket), `priceDelta`, `colorHex` |
| `CareRequirement` | `lightLevel` (enum: low/medium/brightIndirect/direct), `waterFrequencyDays`, `humidity` (enum: low/medium/high), `difficulty` (enum: easy/moderate/expert), `minTempC`, `maxTempC` |
| `Category` | `id`, `name`, `iconName`, `accentColorHex`, `sortOrder` |
| `CartItem` | `plantId`, `potOptionId`, `unitPrice`, `quantity`, `addedAt` (composite key: `plantId + potOptionId`) |
| `CareTask` | `id`, `plantId`, `plantName`, `type` (enum: water/mist/fertilize/rotate/repot), `nextDueDate`, `intervalDays`, `lastCompletedAt`, `notes` |
| `OrderSummary` | `orderId`, `createdAt`, `items`, `subtotal`, `discount`, `deliveryFee`, `total`, `fulfillmentType` (delivery/pickup), `pickupNurseryId`, `status` |
| `NurseryLocation` | `id`, `name`, `address`, `latitude`, `longitude`, `phone`, `openingHours`, `isOpenNow`, `rating`, `services` (e.g., Pickup, Repotting Bar, Terracotta Studio), `imageUrl`, `distanceKm` |
| `UserProfile` | `id`, `name`, `email`, `isGuest`, `avatarUrl`, `preferredNurseryId`, `remindersEnabled`, `useCelsius` |

---

## 6. Storage & Persistence Strategy

### Phase 1 (Local-First — No Backend Required)
- **`SharedPreferences` via `LocalStorageService`** (wrapped behind an abstract `StorageService` interface for easy mocking in tests and future swap to Hive/SQLite/Firebase):
  - `greenora.onboarding_completed` (`bool`)
  - `greenora.user_profile` (`JSON string`)
  - `greenora.favorite_ids` (`List<String>`)
  - `greenora.cart_items` (`JSON string`)
  - `greenora.care_tasks` (`JSON string`)
  - `greenora.order_history` (`JSON string`)
  - `greenora.selected_nursery_id` (`String`)
  - `greenora.preferences` (`JSON string` — reminders, temp unit, last filter)
- **Bundled Seed Data (`assets/data/`):**
  - `plants.json` — 14–18 curated indoor plants & terracotta planters with complete care profiles.
  - `categories.json` — 6 categories.
  - `nurseries.json` — 6–8 partner nursery & pickup locations with realistic coordinates.
  - `care_tips.json` — Seasonal botanical tips displayed on Home.
- **Error & Schema Resilience:** Safe JSON decoding with fallback defaults and a `schemaVersion` key so corrupted/outdated local values never crash startup.
- **Future Backend Extension Point:** All services (`CatalogService`, `AuthService`, `OrderService`, `NurseryService`) expose abstract interfaces so REST/Firebase/Supabase implementations can drop in without rewriting UI or providers.

---

## 7. Image & Asset Strategy

### Local Assets & Icons
- Store bundled media inside:
  - `assets/images/branding/` — splash emblem, empty-state illustrations.
  - `assets/images/onboarding/` — 3 warm editorial onboarding visuals.
  - `assets/images/plants/` — local product images (optimized WebP/JPEG, ≤ 250 KB each, 4:5 aspect ratio).
  - `assets/images/nurseries/` — nursery card thumbnails.
  - `assets/icons/` — optional custom SVG botanical icons.
- Register every subfolder in `pubspec.yaml` and reference paths strictly through `AppAssets` constants (no raw strings in widgets).

### Loading, Caching & Fallback Component
- Create a reusable `GreenoraImage` widget in `lib/core/widgets/`:
  - Supports both local assets (`Image.asset`) and remote URLs (`cached_network_image`, added in Milestone 3 if network imagery is used).
  - Smooth fade-in on load.
  - Warm Cream / Dusty Peach shimmer-style placeholder during load.
  - Graceful fallback card (soft terracotta/peach gradient + botanical icon + plant initial) if an asset or network image fails to load — zero broken image boxes.
  - Rounded clipping and consistent aspect ratios to prevent layout shifts.
- Add `flutter_svg` only if custom SVG icons/illustrations are added.

---

## 8. Maps & Location Strategy

### Recommended Stack (Zero API-Key Friction)
- **Map Rendering:** `flutter_map` + `latlong2` using OpenStreetMap / CartoDB Positron (warm-toned light map tiles that blend harmoniously with Warm Cream & Terracotta!).
- **Location Access (Optional / Graceful Fallback):** `geolocator` to center on the user's current position and compute real-time distance to partner nurseries.
- **External Directions:** `url_launcher` to open native Google Maps / Apple Maps when tapping `Get Directions`.

### Required Platform Configuration (Milestone 6)
- **Android (`AndroidManifest.xml`):** `INTERNET`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, plus `<queries>` intent for `https`/`geo` links.
- **iOS (`Info.plist`):** `NSLocationWhenInUseUsageDescription` explaining nursery distance lookup.

### UX & Fallback States
- **Custom Branded Markers:** Terracotta circular markers for selected nursery; Muted Plum markers for partner studios; soft halo indicator for user location.
- **No-Permission / Denied Fallback:** Never block the map! Default cleanly to a curated city center, show a subtle non-intrusive banner (`"Enable location to sort by nearest nursery"`), and calculate distances from the default hub or hide distance badge gracefully.
- **Offline / Tile Error Handling:** Styled Warm Cream tile background, retry banner, and a **List View toggle** so users can always browse nurseries, view hours, and select a pickup spot even without map tiles.
- **Upgrade Path:** Wrapped in a dedicated `NurseryMapView` widget so switching to `google_maps_flutter` later only touches one file.

---

## 9. Dependencies Plan (Incremental Additions)

| Milestone | Package | Purpose |
| :--- | :--- | :--- |
| Already installed | `material_ui`, `go_router`, `flutter_riverpod`, `shared_preferences`, `intl`, `google_fonts` | Core UI, routing, state, storage, formatting, typography |
| Milestone 3 (if remote URLs used) | `cached_network_image` | Disk/memory caching for remote plant photography |
| Milestone 6 | `flutter_map`, `latlong2` | Interactive tile map with zero API-key setup |
| Milestone 6 | `geolocator` | Optional GPS permission & distance calculation |
| Milestone 6 | `url_launcher` | Open external turn-by-turn directions |

---

## 10. Milestone-Based Execution Roadmap

### Milestone 1 — Core Design System & Shared UI Kit
- Build reusable widgets in `lib/core/widgets/`: `GreenoraButton`, `GreenoraOutlinedButton`, `GreenoraTextField`, `GreenoraCard`, `GreenoraChip`, `GreenoraBadge`, `GreenoraImage`, `SectionHeader`, `EmptyStateView`, `LoadingIndicator`.
- Add `lib/core/constants/storage_keys.dart`, `lib/core/errors/app_failure.dart`, `lib/core/extensions/context_extensions.dart`, `lib/core/utils/validators.dart`, and `lib/core/utils/formatters.dart`.
- **Exit criteria:** Component gallery check passes; `flutter analyze` has 0 warnings.

### Milestone 2 — Models, Seed Data & Local Storage Layer
- Implement all 9 immutable models with JSON serialization (`Plant`, `PotOption`, `CareRequirement`, `Category`, `CartItem`, `CareTask`, `OrderSummary`, `NurseryLocation`, `UserProfile`).
- Author seed JSON files inside `assets/data/` (`plants.json`, `categories.json`, `nurseries.json`, `care_tips.json`).
- Implement `StorageService` interface + `LocalStorageService` (`SharedPreferences`), `CatalogService`, `AuthService` (mock), `OrderService`, and `NurseryService`.
- Create core Riverpod providers in `lib/providers/` for storage initialization, catalog, auth, preferences, and nursery selection.
- **Exit criteria:** Unit tests verify JSON round-trips, seed loading, and persistence read/write/recovery.

### Milestone 3 — Navigation Shell, Splash, Onboarding & Auth
- Build `AppShell` with persistent 5-tab Material 3 `NavigationBar` (`Home`, `Catalog`, `Care`, `Favorites`, `Profile`).
- Upgrade `app_router.dart` with `StatefulShellRoute.indexedStack`, root-level pushed routes, redirect guard, and unknown-route fallback.
- Implement `SplashScreen`, `OnboardingScreen` (3 slides + persistence), and `AuthScreen` (Sign In / Sign Up / Guest with validation).
- **Exit criteria:** Cold-start routing matrix verified across first-launch, guest, signed-out, and signed-in flows.

### Milestone 4 — Discovery, Catalog & Plant Detail
- Implement `HomeScreen` (greeting, location pill, search shortcut, categories, featured carousel, care summary card, tips).
- Implement `CatalogScreen` (live debounced search, quick filter chips, advanced filter/sort bottom sheet, responsive grid, empty state).
- Implement `PlantDetailScreen` (gallery with `Hero` animation, care badges, pot selector with dynamic pricing, wishlist toggle, add-to-cart).
- Wire live `Favorites` state and `FavoritesScreen`.
- **Exit criteria:** Smooth navigation, accurate multi-filter logic, and persisted favorites across app restarts.

### Milestone 5 — Care Tracker, Cart, Checkout & Profile
- Implement `CareScreen` (progress indicator, grouped tasks, mark done + undo, streak counter, add custom task sheet).
- Implement `CartScreen` (quantity steppers, swipe/remove undo, promo code logic, delivery vs. pickup toggle, subtotal math).
- Implement `OrderConfirmationScreen` and persist placed orders into `order_history`.
- Implement `ProfileScreen` (user card / guest upgrade, order history list, notification/unit toggles, sign-out & reset data).
- **Exit criteria:** Full end-to-end purchase and care-completion flows persist reliably offline.

### Milestone 6 — Partner Nurseries Map & Location Features
- Add `flutter_map`, `latlong2`, `geolocator`, and `url_launcher`; update Android/iOS location manifests.
- Implement `NurseriesScreen` with custom Terracotta / Muted Plum pins, bottom preview card, filter chips, `Map / List` toggle, permission fallback, and `Select as Pickup` integration directly into Cart & Home header pill.
- Add `Get Directions` launcher with safe error snackbar if unavailable.
- **Exit criteria:** Works seamlessly with location granted, location denied, and simulated offline/tile-failure states.

### Milestone 7 — Assets Polish, Hardening & Testing Suite
- Integrate final curated botanical images/illustrations (optimized assets + fallback verification).
- Review accessibility (contrast, semantics, dynamic text scaling up to 1.3×, small-screen overflow checks).
- Complete unit, widget, and integration tests (see Section 11).
- Run `flutter analyze`, `flutter test`, and verify debug build checks (`flutter build apk --debug` when Android SDK is ready; note Windows Developer Mode requirement for desktop builds).
- **Exit criteria:** Zero analyzer issues, all unit/widget/integration tests green, clean git diff.

---

## 11. Testing Strategy

### Unit Tests (`test/unit/`)
- **Models:** `fromJson` / `toJson` round-trips, `copyWith`, equality, `CartItem` composite key behavior.
- **Validators & Formatters:** email/password validation, currency formatting (`intl`), date/overdue task calculations.
- **Services & Providers:**
  - `LocalStorageService` with `SharedPreferences.setMockInitialValues`, including corrupted JSON fallback.
  - `CatalogProvider` search, category, pet-safe, light-level, and sort combinations.
  - `CartNotifier` add/merge same pot variant, separate different pot variant, quantity bounds, promo code `BLOOM10`, total calculations, checkout clearing cart & recording order.
  - `CareTaskNotifier` mark-done rescheduling, streak increment, undo behavior.
  - `NurseryService` distance sorting & open-now filtering.

### Widget Tests (`test/widget/`)
- `GreenoraButton`, `GreenoraImage` (fallback render), `EmptyStateView`.
- `OnboardingScreen` swipe & completion CTA.
- `AuthScreen` inline validation errors & guest entry.
- `CatalogScreen` live search filtering & empty state reset.
- `PlantDetailScreen` pot selection updating displayed price & adding to cart.
- `CartScreen` quantity increment/decrement, promo applied, checkout navigation.
- `CareScreen` toggling task completion updates progress counter.
- `NurseriesScreen` list/map toggle and pickup selection (using mocked location/tile layer).

### Integration / Smoke Tests (`integration_test/` or full-app widget flow)
- **Flow A (New User):** Splash → Onboarding → Continue as Guest → Home → Catalog → Filter → Plant Detail → Select Pot → Add to Cart → Cart → Checkout → Order Confirmation.
- **Flow B (Care Ritual):** Home → Care tab → Complete overdue task → Undo → Complete again → Verify streak & persistence.
- **Flow C (Pickup Selection):** Cart → Toggle Nursery Pickup → Nurseries screen (List view fallback) → Select nursery → Confirm pickup address updates in Cart.

### Quality Gates
- `flutter analyze` → `0` errors, `0` warnings.
- `flutter test` → `100%` passing tests before completing each milestone.
- Visual/layout check at narrow phone (`360×640`), standard phone (`390×844`), and large font scale (`1.3×`).

---

## 12. Assumptions & Open Decisions for Approval

1. **Product Domain:** Confirmed as a curated **botanical shop + plant-care companion + local nursery pickup** app.
2. **Backend:** Local-first (`assets/data/*.json` + `SharedPreferences`) with clean service interfaces so Firebase/Supabase/REST can be connected later.
3. **Map Engine:** `flutter_map` + OpenStreetMap/CartoDB tiles (no API key required) with `geolocator` optional permission and a built-in List View fallback.
4. **Currency & Locale:** Default USD (`$`) via `intl` (easy to switch to INR/EUR/GBP in `AppConstants`).
5. **Images:** Placeholder/bundled local assets first with `GreenoraImage` fallbacks so the entire app works offline before final photography is supplied.

---

*Awaiting approval before beginning Milestone 1 implementation.*
