library optional_update;

import 'dart:io';

import 'package:app_versioning/src/device/config/update_config.dart';
import 'package:app_versioning/src/service/optional_update_service.dart';
import 'package:app_versioning/src/util/version.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:in_app_update/in_app_update.dart' as iau;
import 'package:upgrader/upgrader.dart';

export 'default_optional_update_service.dart';

class DefaultOptionalUpdateService implements OptionalUpdateDetailsService {
  final UpdateConfig updateConfig;

  DefaultOptionalUpdateService(this.updateConfig);

  @override
  Future<bool> isOptionalUpdateAvailable(Version currentVersion) async {
    final result = await getOptionalUpdate(currentVersion);
    return result.isUpdateAvailable;
  }

  @override
  Future<OptionalUpdateResult> getOptionalUpdate(Version currentVersion) async {
    try {
      // Check Optional Update on the stores
      if (Platform.isAndroid && updateConfig.appStoreAppId != null) {
        final info = await iau.InAppUpdate.checkForUpdate();
        // Optional Android Update
        return fromPlayStore(info);
      } else if (Platform.isIOS && updateConfig.appStoreAppId != null) {
        // Query AppStore
        final iTunesSearchAPI = ITunesSearchAPI();
        final iTunesResults = await iTunesSearchAPI.lookupById(
          updateConfig.appStoreAppId!,
          country: updateConfig.appstoreCountryCode,
        );
        if (iTunesResults != null) {
          // Parse AppStore response
          final iTunesVersionString = iTunesSearchAPI.version(iTunesResults);
          return fromAppStore(iTunesVersionString, currentVersion);
        }
        return OptionalUpdateResult.none;
      } else {
        print("Cannot get AppUpdate on unsupported platform");
        return OptionalUpdateResult.none;
      }
    } catch (e) {
      print("Error getting optional update");
      print(e);
      return OptionalUpdateResult.none;
    }
  }

  /// Maps the Play Store update check to an [OptionalUpdateResult].
  ///
  /// The Play Store only reports a meaningful version code when an update is
  /// available, so [OptionalUpdateResult.latestVersionCode] is null otherwise.
  @visibleForTesting
  static OptionalUpdateResult fromPlayStore(iau.AppUpdateInfo info) {
    final isUpdateAvailable =
        info.updateAvailability == iau.UpdateAvailability.updateAvailable;
    return OptionalUpdateResult(
      isUpdateAvailable: isUpdateAvailable,
      latestVersionCode: isUpdateAvailable ? info.availableVersionCode : null,
    );
  }

  /// Maps the App Store version string to an [OptionalUpdateResult].
  @visibleForTesting
  static OptionalUpdateResult fromAppStore(
    String? storeVersionString,
    Version currentVersion,
  ) {
    final storeVersion = Version.tryParse(storeVersionString);
    // Check greater version available
    if (storeVersion == null) return OptionalUpdateResult.none;
    return OptionalUpdateResult(
      isUpdateAvailable: storeVersion > currentVersion,
      latestVersion: storeVersion,
    );
  }
}
