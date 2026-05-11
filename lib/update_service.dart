// static const String _manifestUrl = "https://api.jsonbin.io/v3/b/6a003253c0954111d800a091";

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:ota_update/ota_update.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UpdateService {
  static const String binUrl =
      "https://api.jsonbin.io/v3/b/6a003253c0954111d800a091";
  static const String apiKey =
      "\$2a\$10\$jtPvGdwkh6A3mcFMLsySduYWY1.vRPsMcbnL3JRzvL2ZuJYK./FR6";
  static Future<Map<String, dynamic>?> checkUpdates() async {
    try {
      final response = await http.get(
        Uri.parse(binUrl),
        headers: {'X-Master-Key': apiKey},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final serverManifest = data['record'];

        final packageInfo = await PackageInfo.fromPlatform();
        // This is the +1, +2 etc in your pubspec.yaml
        int currentBuild = int.parse(packageInfo.buildNumber);
        int serverBuild = serverManifest['build_number'];

        final prefs = await SharedPreferences.getInstance();
        int lastPromptedBuild = prefs.getInt('ignored_update_build') ?? 0;

        if (serverBuild > currentBuild && serverBuild > lastPromptedBuild) {
          return serverManifest;
        }
      }
    } catch (e) {
      print("Update check error: $e");
    }
    return null;
  }

  static Stream<OtaEvent> downloadAndInstall(String url) {
    return OtaUpdate().execute(url, destinationFilename: 'app_upgrade.apk');
  }
}

