import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class UpgradeService {
  // 1. Where your version info is stored
  static const String _manifestUrl = "https://api.jsonbin.io/v3/b/6a003253c0954111d800a091";

  Future<Map<String, dynamic>?> checkForUpdate() async {
    try {
      final response = await http.get(Uri.parse(_manifestUrl));
      final serverData = json.decode(response.body);
      
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      int currentBuildNumber = int.parse(packageInfo.buildNumber);
      int serverBuildNumber = serverData['build_number'];

      // Only return data if the server version is newer
      if (serverBuildNumber > currentBuildNumber) {
        return serverData;
      }
    } catch (e) {
      print("Update check failed: $e");
    }
    return null;
  }

  Stream<OtaEvent> downloadAndInstall(String url) {
    return OtaUpdate().execute(
      url,
      destinationFilename: 'app_upgrade.apk',
    );
  }
}