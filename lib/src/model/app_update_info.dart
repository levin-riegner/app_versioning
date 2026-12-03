import 'package:app_versioning/app_versioning.dart';

class AppUpdateInfo {
  final Version? currentVersion;
  final Version? minimumVersion;
  final bool isUpdateAvailable;
  final AppUpdateType? updateType;

  /// Latest version published on the App Store (iOS).
  ///
  /// Only populated when the stores are checked for an optional update and
  /// the store reports a parseable version. Always null on Android, where
  /// the Play Store only exposes a version code (see [latestVersionCode]).
  final Version? latestVersion;

  /// Version code of the update available on the Play Store (Android).
  ///
  /// Only populated when an optional update is available on the Play Store.
  /// Always null on iOS.
  final int? latestVersionCode;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.minimumVersion,
    required this.isUpdateAvailable,
    required this.updateType,
    this.latestVersion,
    this.latestVersionCode,
  });

  @override
  String toString() {
    return 'AppUpdateInfo{currentVersion: $currentVersion, minimumVersion: $minimumVersion, isUpdateAvailable: $isUpdateAvailable, updateType: $updateType, latestVersion: $latestVersion, latestVersionCode: $latestVersionCode}';
  }
}

enum AppUpdateType { Optional, Mandatory }
