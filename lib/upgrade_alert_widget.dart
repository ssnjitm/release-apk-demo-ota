import 'package:flutter/material.dart';

class UpgradeAlertWidget extends StatefulWidget {
  final String downloadUrl;
  final String releaseNotes;

  const UpgradeAlertWidget({required this.downloadUrl, required this.releaseNotes});

  @override
  State<UpgradeAlertWidget> createState() => _UpgradeAlertWidgetState();
}

class _UpgradeAlertWidgetState extends State<UpgradeAlertWidget> {
  double? progress;
  bool isDownloading = false;

  void startUpdate() {
    setState(() => isDownloading = true);
    
    UpgradeService().downloadAndInstall(widget.downloadUrl).listen((event) {
      setState(() {
        if (event.value != null) {
          progress = double.tryParse(event.value!)! / 100;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Update Available!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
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
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: const Text("Download & Install Now"),
            ),
        ],
      ),
    );
  }
}