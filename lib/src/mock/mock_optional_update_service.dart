import 'package:app_versioning/src/service/optional_update_service.dart';
import 'package:app_versioning/src/util/version.dart';

class MockOptionalUpdateService implements OptionalUpdateDetailsService {
  final bool updateAvailable;
  final String? latestVersionString;
  final int? latestVersionCode;

  const MockOptionalUpdateService({
    required this.updateAvailable,
    this.latestVersionString,
    this.latestVersionCode,
  });

  @override
  Future<bool> isOptionalUpdateAvailable(Version currentVersion) async {
    return updateAvailable;
  }

  @override
  Future<OptionalUpdateResult> getOptionalUpdate(Version currentVersion) async {
    return OptionalUpdateResult(
      isUpdateAvailable: updateAvailable,
      latestVersion: Version.tryParse(latestVersionString),
      latestVersionCode: latestVersionCode,
    );
  }
}
