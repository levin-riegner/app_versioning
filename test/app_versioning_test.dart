import 'package:flutter_test/flutter_test.dart';
import 'package:app_versioning/app_versioning.dart';
import 'package:app_versioning/src/mock/mock_device_versioning_service.dart';
import 'package:app_versioning/src/mock/mock_minimum_versioning_service.dart';
import 'package:app_versioning/src/mock/mock_optional_update_service.dart';
import 'package:app_versioning/src/service/optional_update_service.dart';
import 'package:in_app_update/in_app_update.dart' as iau;

void main() {
  test('Mandatory Update Required', () async {
    // Init Test Values
    final Version minimumApiVersion = Version.parse("1.2.3");
    final Version currentAppVersion = Version.parse("1.0.0");

    // Setup Mock Service
    final appVersioning = AppVersioning(
      minimumVersioningService: MockMinimumVersioningService(
        minimumIosVersion: minimumApiVersion.toString(),
        minimumAndroidVersion: minimumApiVersion.toString(),
      ),
      appUpdateService: MockDeviceVersioningService(
        currentVersionString: currentAppVersion.toString(),
      ),
      optionalUpdateService: MockOptionalUpdateService(
        updateAvailable: false,
      ),
    );

    // Get App Update Info
    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.currentVersion, currentAppVersion);
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.updateType, AppUpdateType.Mandatory);

    // Get Current Version
    final currentVersion = await appVersioning.getCurrentAppVersion();
    expect(currentVersion, currentAppVersion);
  });

  test('No Update Required', () async {
    // Init Test Values
    final Version minimumApiVersion = Version.parse("0.0.0");
    final Version currentAppVersion = Version.parse("1.0.0");

    // Setup Mock Service
    final appVersioning = AppVersioning(
      minimumVersioningService: MockMinimumVersioningService(
        minimumIosVersion: minimumApiVersion.toString(),
        minimumAndroidVersion: minimumApiVersion.toString(),
      ),
      appUpdateService: MockDeviceVersioningService(
        currentVersionString: currentAppVersion.toString(),
      ),
      optionalUpdateService: MockOptionalUpdateService(
        updateAvailable: false,
      ),
    );

    // Get App Update Info
    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.currentVersion, currentAppVersion);
    expect(appUpdateInfo.isUpdateAvailable, false);
  });

  test('Optional update available', () async {
    // Init Test Values
    final Version minimumApiVersion = Version.parse("0.0.0");
    final Version currentAppVersion = Version.parse("1.0.0");

    // Setup Mock Service
    final appVersioning = AppVersioning(
      minimumVersioningService: MockMinimumVersioningService(
        minimumIosVersion: minimumApiVersion.toString(),
        minimumAndroidVersion: minimumApiVersion.toString(),
      ),
      appUpdateService: MockDeviceVersioningService(
        currentVersionString: currentAppVersion.toString(),
      ),
      optionalUpdateService: MockOptionalUpdateService(
        updateAvailable: true,
      ),
    );

    // Get App Update Info
    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.updateType, AppUpdateType.Optional);
  });

  test('Optional update returns latest store version', () async {
    // Init Test Values
    final Version minimumApiVersion = Version.parse("0.0.0");
    final Version currentAppVersion = Version.parse("1.0.0");

    // Setup Mock Service
    final appVersioning = AppVersioning(
      minimumVersioningService: MockMinimumVersioningService(
        minimumIosVersion: minimumApiVersion.toString(),
        minimumAndroidVersion: minimumApiVersion.toString(),
      ),
      appUpdateService: MockDeviceVersioningService(
        currentVersionString: currentAppVersion.toString(),
      ),
      optionalUpdateService: MockOptionalUpdateService(
        updateAvailable: true,
        latestVersionString: "1.2.0",
        latestVersionCode: 42,
      ),
    );

    // Get App Update Info
    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.updateType, AppUpdateType.Optional);
    expect(appUpdateInfo.latestVersion, Version.parse("1.2.0"));
    expect(appUpdateInfo.latestVersionCode, 42);
  });

  test('Mock service returns latest store version', () async {
    final appVersioning = AppVersioning.mockService(
      minimumVersion: "0.0.0",
      currentVersion: "1.0.0",
      optionalUpdateAvailable: true,
      latestVersion: "2.0.0",
    );

    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.latestVersion, Version.parse("2.0.0"));
    expect(appUpdateInfo.latestVersionCode, isNull);
  });

  test('Latest version is null when the service does not report it', () async {
    final appVersioning = AppVersioning.mockService(
      minimumVersion: "0.0.0",
      currentVersion: "1.0.0",
      optionalUpdateAvailable: true,
    );

    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.latestVersion, isNull);
    expect(appUpdateInfo.latestVersionCode, isNull);
  });

  test('Custom OptionalUpdateService without details keeps working', () async {
    final appVersioning = AppVersioning(
      minimumVersioningService: MockMinimumVersioningService(
        minimumIosVersion: "0.0.0",
        minimumAndroidVersion: "0.0.0",
      ),
      appUpdateService: MockDeviceVersioningService(
        currentVersionString: "1.0.0",
      ),
      optionalUpdateService: _AvailabilityOnlyOptionalUpdateService(true),
    );

    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.updateType, AppUpdateType.Optional);
    expect(appUpdateInfo.latestVersion, isNull);
    expect(appUpdateInfo.latestVersionCode, isNull);
  });

  test('Mandatory update does not report a latest version', () async {
    final appVersioning = AppVersioning.mockService(
      minimumVersion: "1.2.3",
      currentVersion: "1.0.0",
      optionalUpdateAvailable: true,
      latestVersion: "2.0.0",
    );

    final appUpdateInfo = await appVersioning.getAppUpdateInfo();
    expect(appUpdateInfo.isUpdateAvailable, true);
    expect(appUpdateInfo.updateType, AppUpdateType.Mandatory);
    expect(appUpdateInfo.latestVersion, isNull);
  });

  group('DefaultOptionalUpdateService.fromAppStore', () {
    final currentVersion = Version.parse("1.0.0");

    test('newer store version is an available update', () {
      final result = DefaultOptionalUpdateService.fromAppStore(
        "1.1.0",
        currentVersion,
      );
      expect(result.isUpdateAvailable, true);
      expect(result.latestVersion, Version.parse("1.1.0"));
      expect(result.latestVersionCode, isNull);
    });

    test('same store version is reported but not an update', () {
      final result = DefaultOptionalUpdateService.fromAppStore(
        "1.0.0",
        currentVersion,
      );
      expect(result.isUpdateAvailable, false);
      expect(result.latestVersion, Version.parse("1.0.0"));
    });

    test('missing or invalid store version reports nothing', () {
      for (final storeVersion in [null, "", "not-a-version"]) {
        final result = DefaultOptionalUpdateService.fromAppStore(
          storeVersion,
          currentVersion,
        );
        expect(result.isUpdateAvailable, false);
        expect(result.latestVersion, isNull);
      }
    });
  });

  group('DefaultOptionalUpdateService.fromPlayStore', () {
    iau.AppUpdateInfo playStoreInfo(
      iau.UpdateAvailability availability,
      int? availableVersionCode,
    ) {
      return iau.AppUpdateInfo(
        updateAvailability: availability,
        immediateUpdateAllowed: true,
        immediateAllowedPreconditions: null,
        flexibleUpdateAllowed: true,
        flexibleAllowedPreconditions: null,
        availableVersionCode: availableVersionCode,
        installStatus: iau.InstallStatus.unknown,
        packageName: "com.example.app",
        clientVersionStalenessDays: null,
        updatePriority: 0,
      );
    }

    test('available update reports its version code', () {
      final result = DefaultOptionalUpdateService.fromPlayStore(
        playStoreInfo(iau.UpdateAvailability.updateAvailable, 42),
      );
      expect(result.isUpdateAvailable, true);
      expect(result.latestVersionCode, 42);
      expect(result.latestVersion, isNull);
    });

    test('no update ignores the version code', () {
      final result = DefaultOptionalUpdateService.fromPlayStore(
        playStoreInfo(iau.UpdateAvailability.updateNotAvailable, 7),
      );
      expect(result.isUpdateAvailable, false);
      expect(result.latestVersionCode, isNull);
    });
  });
}

class _AvailabilityOnlyOptionalUpdateService implements OptionalUpdateService {
  final bool updateAvailable;

  const _AvailabilityOnlyOptionalUpdateService(this.updateAvailable);

  @override
  Future<bool> isOptionalUpdateAvailable(Version currentVersion) async {
    return updateAvailable;
  }
}
