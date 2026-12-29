# GREENORA

**Chest Number:** `269`  
**App Name:** `GREENORA`  
**Platform:** Flutter (Android, iOS, Web) — Material 3  
**Package ID:** `com.greenora.greenora` | **Version:** `1.0.0+1`  
**Repository:** `24BIT108`

> A calm, offline-first community gardening and plant-care companion designed with a warm botanical palette: **Terracotta** (`#C8795B`), **Dusty Peach** (`#E8C9B5`), **Warm Cream** (`#F7F0E6`), **Muted Plum** (`#766477`), **Dark Cocoa** (`#493B36`), and **White** (`#FFFFFF`), with full Light and Dark theme support.

---

## Features

- **Home Dashboard:** Editorial hero banner, live dashboard search, quick actions, garden snapshot stats, featured gardens (navigating to full details), upcoming events with persisted RSVP toggles, and dismissible announcements.
- **Explore Gardens & Details:** Curated garden directory with high-resolution cached photography, offline asset fallbacks, search, category filters, sorting (`Recommended`, `Most Members`, `Highest Rated`, `Nearest`), favorites, gallery preview, facilities, activities, member lists, and live join/leave membership tracking.
- **Interactive Map Integration:** OpenStreetMap view powered by `flutter_map` and `geolocator` with labelled sample coordinates, marker selection, zoom controls, current-location permission handling, and external turn-by-turn directions via `url_launcher`.
- **Community Feed & Social:** Gardening posts and pinned announcements, device photo upload (`image_picker` gallery/camera) with validation and preview, draft-discard confirmation dialogs, immediate like/unlike counters, and interactive comments persisted locally.
- **Learning Hub & Progress Tracking:** Six core gardening categories (*Beginner Gardening*, *Organic Gardening*, *Composting*, *Plant Care*, *Water Management*, *Sustainable Gardening*) with step-by-step checklists, live completion percentages, bookmarks, and topic details.
- **Activities & Events:** Separated into *Upcoming*, *Registered*, and *Completed* tabs with event detail sheets, registration/cancellation confirmation dialogs, and local persistence.
- **My Progress & Gardening Tasks:** Visual progress dashboard (radial ring, weekly activity bar chart, goal breakdown, achievements) alongside a full Task Manager supporting create, edit, delete, due dates, overdue highlights, and pending/completed tabs.
- **User Profile:** Editable bio, name, location, email, device avatar photo picker, joined/saved gardens, learning history, activity history, and live theme switcher.
- **Unified Search & Notification Center:** Single search across gardens, learning topics, and community posts, plus an in-app notification center with category filters, live unread badge, and persistent read/unread state.
- **Offline-First Persistence & UI Polish:** Local database using `hive_ce` / `hive_ce_flutter` (10 boxes with `SharedPreferences` fallback), reusable `EmptyStateView`, semantic `AppSnackBar`, smooth fade+slide route transitions (`greenoraPage`), and responsive layouts tested at `360×640` (`1.3x` text scale).

---

## End Users

1. **Beginner & Home Gardeners** — People starting balcony, terrace, or courtyard gardens who need simple step-by-step guides, watering reminders, and task scheduling.
2. **Urban Community Garden Members** — Residents joining local neighborhood plots to track events, workshops, seedling swaps, shared facilities, and member updates.
3. **Garden Stewards & Organizers** — Community leads posting seasonal announcements, hosting workshops, coordinating member participation, and sharing organic care practices.
4. **Eco-Conscious Learners & Enthusiasts** — Users interested in composting, sustainable water management, organic growing, and tracking personal gardening milestones offline.

---

## Workflow (Technical)

### 1. High-Level Architecture

```mermaid
flowchart TD
    UI["Presentation Layer (14 Screens + Reusable Widgets)"]
    Router["GoRouter (StatefulShellRoute + greenoraPage Transitions)"]
    State["Riverpod Notifiers & Providers (12 Modules)"]
    Services["Services (ImagePicker, LocationService, Storage Fallbacks)"]
    DB["Hive CE Local Database (10 Persistent Boxes)"]
    Ext["External APIs (OpenStreetMap Tiles, Cached Images, Maps Intent)"]

    UI --> Router
    UI <--> State
    State <--> Services
    State <--> DB
    Services --> Ext
    UI --> Ext
```

### 2. Core Technical Stack

| Layer | Technology / Package | Responsibility |
| --- | --- | --- |
| **Framework & UI** | Flutter `3.50.3` / Dart `3.14.3` (`material_ui`) | Material 3 responsive light & dark themes, custom typography & spacing |
| **Navigation** | `go_router` (`18.2.1`) | 5-tab stateful bottom navigation shell + 9 animated pushed routes |
| **State Management** | `flutter_riverpod` (`3.5.0`) | Reactive `Notifier` / `Provider` state synced across screens |
| **Offline Database** | `hive_ce` (`2.28.0`) & `hive_ce_flutter` (`2.8.0`) | Persistent boxes: `profile`, `gardens`, `favorites`, `posts`, `likes`, `comments`, `learning`, `tasks`, `events`, `notifications` |
| **Fallback Storage** | `shared_preferences` (`2.5.6`) | Lightweight persistence fallback when Hive is uninitialized (e.g., isolated widget tests) |
| **Maps & Location** | `flutter_map`, `latlong2`, `geolocator`, `url_launcher` | Interactive OpenStreetMap tiles, sample markers, GPS permissions, directions |
| **Media & Images** | `cached_network_image`, `image_picker` | Cached remote photography with bundled asset fallbacks + device gallery/camera selection |

### 3. Runtime & Data Flow

1. **App Startup (`main.dart`):** Initializes `GreenoraLocalDatabase.instance.init()` to open all 10 Hive CE boxes before mounting `ProviderScope` and `GreenoraApp`.
2. **Routing & State Preservation:** `GoRouter` uses `StatefulShellRoute.indexedStack` to preserve scroll and filter state across the 5 main tabs (`Home`, `Explore`, `Community`, `Learn`, `Profile`). Pushed routes use shared fade + slide transitions (`greenoraPage`).
3. **Read/Write Cycle:** Screens watch Riverpod providers (`gardensProvider`, `communityFeedProvider`, `learningTopicsProvider`, `rsvpEventIdsProvider`, `tasksManagerProvider`, `userProfileProvider`, `notificationsProvider`). User actions update in-memory state immediately for zero-latency UI feedback and asynchronously persist changes to Hive CE (with `SharedPreferences` fallback).
4. **Media & Permissions:** `GreenoraImage` loads cached network images with Material 3 progress indicators and falls back seamlessly to verified bundled assets in `assets/images/gardening/` or a botanical gradient card if offline. Location and photo permissions are requested gracefully with status banners and error SnackBars.
5. **Testing & Release Pipeline:**
   - **Static analysis:** `flutter analyze` (`0` issues)
   - **Automated tests:** `flutter test` (`71/71` unit & widget tests, including disk-backed Hive reopen persistence and `360×640` at `1.3x` text scale overflow checks across all 14 screens)
   - **Android release builds:** Built with JDK 21 into `apk/` (`GREENORA-v1.0.0+1-release.apk` — 58.59 MB, `GREENORA-v1.0.0+1-release.aab` — 57.46 MB)

### 4. Folder Structure

```text
Source-Code/GREENORA/
├── lib/
│   ├── main.dart                 # App entry point & Hive CE initialization
│   ├── app/                      # Root app widget & GoRouter configuration
│   ├── core/                     # Theme, constants, assets, SnackBar, EmptyStateView, GreenoraImage
│   ├── models/                   # Typed data models (Garden, Post, Event, Topic, Task, Profile, Notification)
│   ├── services/                 # Hive CE local DB, storage services, location & image picker wrappers
│   ├── providers/                # Riverpod state providers
│   └── features/                 # home, explore, nurseries (map), community, learn, events, progress, tasks, profile, search, notifications
├── assets/images/                # Generated hero banner & bundled offline fallback gardening photos
├── android/                      # Branded adaptive/legacy icons, light/dark splash screen, permissions
└── test/                         # Unit tests, Hive persistence tests, widget & responsive UI tests
```

---

## Setup & Commands

```powershell
cd Source-Code/GREENORA
flutter pub get
flutter analyze
flutter test
flutter build web --no-pub
```

For Android release builds (using JDK 21):

```powershell
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```
