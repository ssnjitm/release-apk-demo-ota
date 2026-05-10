import 'package:flutter/material.dart';
import 'update_service.dart';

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
    final updateData = await UpdateService.checkAndGetUpdate();
    if (updateData != null && mounted) {
      showModalBottomSheet(
        context: context,
        isDismissible: false, // Prevent user from closing it
        enableDrag: false,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (context) => Upload(
          url: updateData['url'],
          notes: updateData['release_notes'],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Managed Update App")),
      body: Center(
        child: Text("Count: $_count", style: const TextStyle(fontSize: 40)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _count++),
        child: const Icon(Icons.add),
      ),
    );
  }
}