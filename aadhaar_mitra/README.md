# Aadhaar Mitra (one APK)

Offline Android app, skeuomorphic UI, Tamil / English.

- **Documents**: pick a service (new Aadhaar, name, address, DOB, relationship) and get the UIDAI document checklist.
- **Find center**: filter by district, open-now status, call, directions, "near me" via Google Maps.
- **Ask a query**: type a question (English, Tanglish or Tamil) and get an automatic answer from the UIDAI list.

## Get the APK without installing Flutter
1. Create a GitHub repo and upload everything in this folder (keep `.github/workflows/build_apk.yml`).
2. Repo -> Actions -> "Build APK" -> Run workflow.
3. When it finishes, download the `aadhaar-mitra-apk` artifact and install `app-release.apk` on your phone.

## Or build locally
```
flutter create --platforms=android --project-name aadhaar_mitra --org com.aadhaarmitra .
rm -f test/widget_test.dart
flutter pub get && flutter test
flutter build apk --release
```
The release APK is signed with the debug key: fine for testing and sideloading, not for Play Store.

## Data you maintain
- `assets/data/aadhaar_docs.json`: documents, rules, keywords (generated from the UIDAI PDF; edit when UIDAI changes the list).
- `assets/data/centers.json`: **sample data**. Replace with real centers (match UIDAI's official center locator). Remove `"sample": true` on real entries.

## App icon and logo
The icon and loading animation use an original brass medallion. The official Aadhaar logo is **not** used:
UIDAI allows it only with prior written permission, and this is an unofficial app. Icon files are in
`assets/icon/` (`icon.png`, `icon_fg.png`, `playstore_512.png`); CI turns them into the Android icons with
`dart run flutter_launcher_icons`. To test locally run the same command after `flutter pub get`.
