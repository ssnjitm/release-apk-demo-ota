import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ota_update/ota_update.dart';
import 'update_service.dart';

class UpgradeAlertWidget extends StatefulWidget {
  final String downloadUrl;
  final String releaseNotes;
  final int buildNumber;

  const UpgradeAlertWidget({
    required this.downloadUrl,
    required this.releaseNotes,
    required this.buildNumber,
  });

  @override
  State<UpgradeAlertWidget> createState() => _UpgradeAlertWidgetState();
}

class _UpgradeAlertWidgetState extends State<UpgradeAlertWidget> {
  double? progress;
  bool isDownloading = false;

  void startUpdate() async {
    setState(() => isDownloading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ignored_update_build', widget.buildNumber);

    UpdateService.downloadAndInstall(widget.downloadUrl).listen((event) {
      if (event.status != OtaStatus.DOWNLOADING) {
        if (mounted) {
          Navigator.of(context).pop(); // Close bottom sheet
        }
      } else {
        setState(() {
          if (event.value != null) {
            progress = double.tryParse(event.value!)! / 100;
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Update Available!",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(widget.releaseNotes),
            const SizedBox(height: 20),
            if (isDownloading) ...[
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 10),
              Text("${((progress ?? 0) * 100).toInt()}%"),
            ] else
              ElevatedButton(
                onPressed: startUpdate,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text("Update Now"),
              ),
          ],
        ),
      ),
    );
  }
}
