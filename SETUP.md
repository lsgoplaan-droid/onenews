# OneNewsApp Setup Guide

## 1. Fill in API Keys

Copy `.env.example` to `.env` and populate:

| Key | Where to get it |
|-----|----------------|
| `NEWS_API_KEY` | https://newsapi.org (free: 100 req/day) |
| `GUARDIAN_API_KEY` | https://open-platform.theguardian.com (free, unlimited) |
| `SUPABASE_URL` | Supabase dashboard → Project Settings → API |
| `SUPABASE_ANON_KEY` | Supabase dashboard → Project Settings → API |

## 2. Create Supabase `favorites` Table

Run this SQL in your Supabase SQL editor:

```sql
create table favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  article_url text not null,
  title text,
  description text,
  image_url text,
  source text,
  published_at timestamptz,
  category text,
  created_at timestamptz default now(),
  unique(user_id, article_url)
);

alter table favorites enable row level security;

create policy "Users manage own favorites" on favorites
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
```

## 3. Enable OAuth Providers in Supabase

Supabase Dashboard → Authentication → Providers:
- Enable **Google** → add your Client ID + Secret from Google Cloud Console
- Enable **Facebook** → add App ID + Secret from Meta Developer Portal

## 4. Android: Google Sign-In

Add `google-services.json` (from Firebase Console or Google Cloud) to:
```
android/app/google-services.json
```

Add to `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Add to `android/build.gradle` dependencies:
```gradle
classpath 'com.google.gms:google-services:4.4.2'
```

## 5. Android: Facebook Login

Add to `android/app/src/main/res/values/strings.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="facebook_app_id">YOUR_FACEBOOK_APP_ID</string>
    <string name="fb_login_protocol_scheme">fbYOUR_FACEBOOK_APP_ID</string>
    <string name="facebook_client_token">YOUR_FACEBOOK_CLIENT_TOKEN</string>
</resources>
```

## 6. iOS: Info.plist additions

Add to `ios/Runner/Info.plist`:
```xml
<!-- Google Sign-In -->
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>YOUR_REVERSED_CLIENT_ID</string>
    </array>
  </dict>
</array>

<!-- Facebook -->
<key>FacebookAppID</key>
<string>YOUR_FACEBOOK_APP_ID</string>
<key>FacebookClientToken</key>
<string>YOUR_FACEBOOK_CLIENT_TOKEN</string>
<key>FacebookDisplayName</key>
<string>OneNews</string>
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>fbapi</string>
  <string>fb-messenger-share-api</string>
</array>
```

## 7. Supabase Deep Link (OAuth callback)

Add to Android `AndroidManifest.xml` inside `<activity>`:
```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data android:scheme="io.supabase.onenews" android:host="login-callback" />
</intent-filter>
```

In Supabase Dashboard → Authentication → URL Configuration:
- Add redirect URL: `io.supabase.onenews://login-callback`

## 8. Run the App

```bash
flutter pub get
flutter run
```

## 9. Build APK to D: drive

```bash
flutter build apk --release
# APK output: build/app/outputs/flutter-apk/app-release.apk
# Copy to D:/build/onenews/ manually or:
# flutter build apk --release && cp build/app/outputs/flutter-apk/app-release.apk D:/build/onenews/
```
