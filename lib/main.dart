import 'dart:math';
import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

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

  void jumpToRoom({required bool isHost}) {
    if (roomController.text.trim().isEmpty || nameController.text.trim().isEmpty) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LiveVoiceRoomPage(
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
      appBar: AppBar(title: const Text('Voice Ludo - Part 1')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Apna Naam Likhein',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: roomController,
              decoration: const InputDecoration(
                labelText: 'Room ID (e.g. room101)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => jumpToRoom(isHost: true),
                child: const Text('Create Room (Host Banein)'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => jumpToRoom(isHost: false),
                child: const Text('Join Room (Audience Banein)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LiveVoiceRoomPage extends StatelessWidget {
  final String roomID;
  final String userID;
  final String userName;
  final bool isHost;

  const LiveVoiceRoomPage({
    super.key,
    required this.roomID,
    required this.userID,
    required this.userName,
    required this.isHost,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ZegoUIKitPrebuiltLiveAudioRoom(
        appID: 141786225, // <-- YAHAN APNA APP ID DALEIN
        appSign: '55c0a0492f098456cd0fa1a1223907f0224f118f89a6bfbd809f124583c02572', // <-- YAHAN APNA APP SIGN DALEIN
        userID: userID,
        userName: userName,
        roomID: roomID,
        config: isHost
            ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
            : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
      ),
    );
  }
}
