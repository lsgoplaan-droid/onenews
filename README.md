# OneNews

A Flutter news app for Android and iOS that aggregates headlines from multiple sources with category filtering, search, favorites, and Google/Facebook sign-in.

## Features

- **News feed** — headlines from GNews API and The Guardian, merged and deduplicated
- **Categories** — World, Politics, Business, Technology, Finance, Trading, Health, Science, Sports
- **Region filter** — All, Singapore, India, US, UK, Tamilnadu
- **Search** — full-text article search with 500 ms debounce
- **Favorites** — save articles to Supabase (synced across devices)
- **Dark mode** — persisted across restarts
- **List / Grid view** — toggle per category
- **Auto-refresh** — news refreshes every hour in the background

## Tech Stack

| Layer | Package |
|---|---|
| UI | Flutter 3.41 |
| State | Riverpod 2 |
| Navigation | go_router |
| Auth + DB | Supabase (Google & Facebook OAuth) |
| News | GNews API + The Guardian API |
| Images | cached_network_image |
| Sharing | share_plus |

## Setup

See [SETUP.md](SETUP.md) for step-by-step instructions covering API keys, Supabase table creation, and OAuth configuration.

## Build

```bash
# Install dependencies
flutter pub get

# Run on device
flutter run

# Release APK
flutter build apk --release
```

## Environment

Copy `.env.example` to `.env` and fill in your keys — the file is gitignored and bundled as an asset at build time.
