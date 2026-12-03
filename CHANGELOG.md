# Changelog

All notable changes to this project will be documented in this file.

## Unreleased

### Added

- `AppUpdateInfo.latestVersion` (App Store) and `AppUpdateInfo.latestVersionCode` (Play Store) report the latest version found when checking for an optional update.
- `OptionalUpdateDetailsService` lets custom optional update services report the store version. Services implementing only `OptionalUpdateService` keep working, with both fields left `null`.

## 1.5.0

### Changed

- Widened `firebase_remote_config` constraint to support v6 and v7, so consumers can adopt `firebase_core` v5.
- Widened `in_app_update` constraint to support v4 and v5. v5 uses Flutter's built-in Kotlin and requires Flutter 3.44 or later.
- `firebase_remote_config` v7 requires Android minSdk 24 and Firebase iOS SDK 13 (iOS 15 or later).

## 1.4.0

### Changed

- Widened `package_info_plus` constraint to support v8, v9 and v10.
- Upgraded `upgrader` to `^13.1.0`, the first release that allows `package_info_plus` v10. It no longer depends on `device_info_plus` and requires Flutter 3.27.0 or later.

## 1.3.0

### Changed

- Widened `package_info_plus` constraint to support both v8 and v9.

## 1.2.3

### Changed

- Updated Firebase Remote Config to latest version.

## 1.2.2

### Changed

- Updated all dependencies to latest versions.

## 1.2.1

### Changed

- Updated dependencies for Apple Privacy Transparency.
- Updated min Dart SDK to 3.3.0

## 1.2.0

### Changed

- Updated all dependencies to latest versions.
- Updated min Dart SDK to 3.2.0.

## 1.1.0

### Added

- Documentation for pub.dev.

### Changed

- Updated all dependencies to latest versions.

## 1.0.5

### Changed

- Updated all dependencies to latest versions.

## 1.0.4

### Changed

- Updated all dependencies to latest versions.

## 1.0.3

### Changed

- Updated firebase_remote_config dependency to latest version.

## 1.0.2

### Added

- Public Release.
