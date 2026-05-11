import 'package:flutter/material.dart';
import 'update_service.dart';
import 'upgrade_alert_widget.dart';

void main() => runApp(const MaterialApp(home: CounterApp()));

class CounterApp extends StatefulWidget {
  const CounterApp({super.key});
  @override
  State<CounterApp> createState() => _CounterAppState();
}

class _CounterAppState extends State<CounterApp> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    // Check for updates after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _initUpdateCheck());
  }

  Future<void> _initUpdateCheck() async {
    final updateData = await UpdateService.checkUpdates();
    if (updateData != null && mounted) {
      showModalBottomSheet(
        context: context,
        isDismissible: false, // Prevent user from closing it
        enableDrag: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => UpgradeAlertWidget(
          downloadUrl: updateData['url'],
          releaseNotes: updateData['release_notes'],
          buildNumber: updateData['build_number'],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(title: const Text("Managed Update App V1.1.4")),
        body: Center(
          child: Text("Count: $_count", style: const TextStyle(fontSize: 40)),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => setState(() => _count++),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
