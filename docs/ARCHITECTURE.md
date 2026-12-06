# QITHARA — Architecture

## Layers (Clean Architecture, feature-first)

```
lib/
├── main.dart / app.dart            composition root + MaterialApp.router
├── core/
│   ├── config/app_config.dart      --dart-define configuration (no secrets)
│   ├── theme/                      Design system (Ivory/Burgundy/Deep Red…)
│   ├── localization/app_strings.dart  AR/EN strings + RTL/LTR
│   ├── router/app_router.dart      go_router graph + deep links
│   ├── settings/                   locale/theme/notification prefs (AsyncNotifier)
│   ├── network/                    Dio client, auth token, connectivity service
│   ├── db/app_database.dart        SQLite schema v1 (offline source of truth)
│   ├── services/                   audio, download manager, favorites, history,
│   │                               notifications, sync
│   ├── error/                      typed AppException hierarchy
│   ├── di/providers.dart           Riverpod dependency graph
│   └── utils/                      Arabic normalizer, formatters
├── features/
│   ├── hymns/
│   │   ├── domain/entities/        Hymn, Category, MediaAsset, PagedResult
│   │   ├── data/models/            JSON <-> entity <-> DB mapping
│   │   ├── data/datasources/       remote (Dio) + local (SQLite)
│   │   ├── data/repositories/      network-first, cache-fallback repository
│   │   └── presentation/           search, detail, listen, learn, hazzat, category
│   ├── home/ splash/ favorites/ downloads/ notifications/ profile/ settings/ about/
└── shared/widgets/                 HymnCard, SectionHeader, EmptyState, OfflineBar…
```

## State management
Riverpod only. Screens watch `*ControllerProvider`s; data comes from
repositories, never from widgets. Tests override providers with fakes.

## Offline-first data flow

```
UI → Controller (Riverpod) → HymnRepository
                                ├─ online?  → HymnRemoteDataSource (Dio) → upsert cache → return
                                └─ offline? → HymnLocalDataSource (SQLite) → return
Media files: DownloadManager → <docs>/downloads/<mediaId>.<ext> (+ SQLite row)
Players resolve each asset to a local file when downloaded, else the URL.
On reconnect: ConnectivityBanner triggers repository.refresh() and the
sync_queue table is flushed by SyncService (account backend optional).
```

## Database schema (v1)
`categories`, `hymns`, `media_assets`, `downloads`, `favorites`,
`history`, `notifications`, `sync_queue` — every entity carries an ID and
timestamps; see `core/db/app_database.dart`.

## Scaling to thousands of hymns
- All lists are paginated end-to-end (`PagedResult`, `page`/`pageSize`/`hasMore`).
- SQLite indexes on `hymns(category_id)` and `hymns(title_ar)`.
- Search runs server-side when online; the local fallback is normalized and indexed.
- Media is keyed strictly by `mediaId`; assets never attach to a hymn randomly.
- Adding content requires **zero app changes** — only admin panel data.
