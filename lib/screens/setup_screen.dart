import 'package:flutter/material.dart';
import '../config_manager.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _server1Controller = TextEditingController();
  final _server2Controller = TextEditingController();

  String currentServer1 = "";
  String currentServer2 = "";

  @override
  void initState() {
    super.initState();
    _loadBaseUrls();
  }

  // 🔹 Load both server URLs
  Future<void> _loadBaseUrls() async {
    final url1 = await ConfigManager.getBaseUrl();
    final url2 = await ConfigManager.getBaseUrl2(); // <-- new method we’ll add next

    setState(() {
      currentServer1 = url1;
      currentServer2 = url2;
      _server1Controller.text = url1;
      _server2Controller.text = url2;
    });
  }

  // 🔹 Save both server URLs
  Future<void> _saveBaseUrls() async {
    await ConfigManager.setBaseUrl(_server1Controller.text.trim());
    await ConfigManager.setBaseUrl2(_server2Controller.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Servers updated successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Server Setup")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Server Configuration",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Text("Current Server 1: $currentServer1"),
            const SizedBox(height: 8),
            TextField(
              controller: _server1Controller,
              decoration: const InputDecoration(
                labelText: "Server 1 URL (e.g. http://systech.my:5129)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            Text("Current Server 2: $currentServer2"),
            const SizedBox(height: 8),
            TextField(
              controller: _server2Controller,
              decoration: const InputDecoration(
                labelText: "Server 2 URL (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                onPressed: _saveBaseUrls,
                label: const Text("Save Changes"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
