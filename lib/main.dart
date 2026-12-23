import 'dart:math';
import 'package:flutter/material.dart';
import 'room_page.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController roomController = TextEditingController(text: 'room101');
  final TextEditingController nameController = TextEditingController(text: 'Ali');
  final String userID = 'user_${Random().nextInt(99999)}';
  bool isHost = true;

  void enterRoom() {
    if (roomController.text.trim().isEmpty || nameController.text.trim().isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VoiceLudoRoomPage(
          roomID: roomController.text.trim(),
          userID: userID,
          userName: nameController.text.trim(),
          isHost: isHost,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141829),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2544),
        foregroundColor: Colors.white,
        title: const Text('Voice Ludo Party'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.casino, size: 72, color: Colors.amber),
            const SizedBox(height: 12),
            const Text(
              'Ludo + Live Voice + Gifts',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Apna Naam',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1F2544),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: roomController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Room ID (e.g. room101)',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1F2544),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Host (Room Banayein)')),
                    selected: isHost,
                    onSelected: (_) => setState(() => isHost = true),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Guest (Join Karein)')),
                    selected: !isHost,
                    onSelected: (_) => setState(() => isHost = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: enterRoom,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Enter Voice Ludo Room',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
