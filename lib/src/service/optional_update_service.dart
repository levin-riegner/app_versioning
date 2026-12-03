import 'package:app_versioning/src/util/version.dart';

abstract class OptionalUpdateService {
  Future<bool> isOptionalUpdateAvailable(Version currentVersion);
}

/// An [OptionalUpdateService] that also reports which version the store has.
///
/// Implement this instead of [OptionalUpdateService] to populate
/// [AppUpdateInfo.latestVersion] and [AppUpdateInfo.latestVersionCode].
/// Services implementing only [OptionalUpdateService] keep working, with
/// those fields left null.
abstract class OptionalUpdateDetailsService implements OptionalUpdateService {
  Future<OptionalUpdateResult> getOptionalUpdate(Version currentVersion);
}

class OptionalUpdateResult {
  final bool isUpdateAvailable;

  /// Latest version published on the App Store (iOS).
  final Version? latestVersion;

  /// Version code of the available Play Store update (Android).
  final int? latestVersionCode;

  const OptionalUpdateResult({
    required this.isUpdateAvailable,
    this.latestVersion,
    this.latestVersionCode,
  });

  static const OptionalUpdateResult none =
      OptionalUpdateResult(isUpdateAvailable: false);

  @override
  String toString() {
    return 'OptionalUpdateResult{isUpdateAvailable: $isUpdateAvailable, latestVersion: $latestVersion, latestVersionCode: $latestVersionCode}';
  }
}
