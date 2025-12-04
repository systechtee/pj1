import 'package:flutter/material.dart';
import '../config_manager.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _controller = TextEditingController();
  String currentUrl = "";

  @override
  void initState() {
    super.initState();
    _loadBaseUrl();
  }

  Future<void> _loadBaseUrl() async {
    final url = await ConfigManager.getBaseUrl();
    setState(() {
      currentUrl = url;
      _controller.text = url;
    });
  }

  Future<void> _saveBaseUrl() async {
    await ConfigManager.setBaseUrl(_controller.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Server updated successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Server Setup")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text("Current Server: $currentUrl"),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: "Enter Server URL (e.g. http://systech.my:5129)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveBaseUrl,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
