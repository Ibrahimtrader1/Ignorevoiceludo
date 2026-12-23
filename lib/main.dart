import 'dart:math';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';

// ============== YAHAN APNI DETAILS DALEIN ==============
const int zegoAppID = 141786225; // Apna ZEGOCLOUD AppID
const String zegoAppSign = '55c0a0492f098456cd0fa1a1223907f0224f118f89a6bfbd809f124583c02572'; // Apna ZEGOCLOUD AppSign
const String serverUrl = 'https://voice-ludo-server.onrender.com'; // Apna Render URL
// =====================================================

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
                label: const Text(
                  'Enter Voice Ludo Room',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VoiceLudoRoomPage extends StatefulWidget {
  final String roomID;
  final String userID;
  final String userName;
  final bool isHost;

  const VoiceLudoRoomPage({
    super.key,
    required this.roomID,
    required this.userID,
    required this.userName,
    required this.isHost,
  });

  @override
  State<VoiceLudoRoomPage> createState() => _VoiceLudoRoomPageState();
}

class _VoiceLudoRoomPageState extends State<VoiceLudoRoomPage> {
  late IO.Socket socket;
  int tabIndex = 0; // 0 = Ludo Board, 1 = Voice Room
  bool connected = false;

  int coins = 1000;
  int diamonds = 0;

  List<Map<String, dynamic>> players = [];
  int turnIndex = 0;
  String phase = 'WAITING';
  int lastDice = 0;
  List<int> validTokens = [];
  String? winner;

  // 52-cell global clockwise Ludo track (row, col)
  static const List<List<int>> track = [
    [6, 1], [6, 2], [6, 3], [6, 4], [6, 5],
    [5, 6], [4, 6], [3, 6], [2, 6], [1, 6], [0, 6],
    [0, 7], [0, 8],
    [1, 8], [2, 8], [3, 8], [4, 8], [5, 8],
    [6, 9], [6, 10], [6, 11], [6, 12], [6, 13], [6, 14],
    [7, 14], [8, 14],
    [8, 13], [8, 12], [8, 11], [8, 10], [8, 9],
    [9, 8], [10, 8], [11, 8], [12, 8], [13, 8], [14, 8],
    [14, 7], [14, 6],
    [13, 6], [12, 6], [11, 6], [10, 6], [9, 6],
    [8, 5], [8, 4], [8, 3], [8, 2], [8, 1], [8, 0],
    [7, 0], [6, 0],
  ];

  static const Set<int> safeSpots = {0, 8, 13, 21, 26, 34, 39, 47};

  static const List<List<List<int>>> homeBases = [
    [[1, 1], [1, 4], [4, 1], [4, 4]],       // Red (slot 0)
    [[1, 10], [1, 13], [4, 10], [4, 13]],   // Green (slot 1)
    [[10, 10], [10, 13], [13, 10], [13, 13]], // Yellow (slot 2)
    [[10, 1], [10, 4], [13, 1], [13, 4]],   // Blue (slot 3)
  ];

  static const List<List<List<int>>> homeStretches = [
    [[7, 1], [7, 2], [7, 3], [7, 4], [7, 5]],     // Red
    [[1, 7], [2, 7], [3, 7], [4, 7], [5, 7]],     // Green
    [[7, 13], [7, 12], [7, 11], [7, 10], [7, 9]], // Yellow
    [[13, 7], [12, 7], [11, 7], [10, 7], [9, 7]], // Blue
  ];

  static const List<Color> slotColors = [
    Colors.red,
    Colors.green,
    Color(0xFFE0A800),
    Colors.blue,
  ];

  @override
  void initState() {
    super.initState();
    connectSocket();
  }

  void connectSocket() {
    socket = IO.io(
      serverUrl,
      IO.OptionBuilder().setTransports(['websocket']).disableAutoConnect().build(),
    );

    socket.onConnect((_) {
      if (!mounted) return;
      setState(() => connected = true);
      socket.emit('get_wallet', {'userId': widget.userID});
      socket.emit('join_ludo', {
        'roomId': widget.roomID,
        'userId': widget.userID,
        'userName': widget.userName,
      });
    });

    socket.onDisconnect((_) {
      if (!mounted) return;
      setState(() => connected = false);
    });

    socket.on('wallet_update', (data) {
      if (!mounted) return;
      final map = Map<String, dynamic>.from(data);
      setState(() {
        coins = (map['coins'] ?? coins) as int;
        diamonds = (map['diamonds'] ?? diamonds) as int;
      });
    });

    socket.on('game_state', (data) {
      if (!mounted) return;
      final map = Map<String, dynamic>.from(data);
      setState(() {
        players = (map['players'] as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        turnIndex = (map['turnIndex'] ?? 0) as int;
        phase = (map['phase'] ?? 'WAITING') as String;
        lastDice = (map['lastDice'] ?? 0) as int;
        validTokens = ((map['validTokens'] ?? []) as List).map((e) => e as int).toList();
        winner = map['winner'] as String?;
      });
    });

    socket.on('dice_rolled', (data) {
      if (!mounted) return;
      final map = Map<String, dynamic>.from(data);
      setState(() {
        lastDice = (map['dice'] ?? 0) as int;
        validTokens = ((map['validTokens'] ?? []) as List).map((e) => e as int).toList();
      });
    });

    socket.on('gift_received', (data) {
      if (!mounted) return;
      final map = Map<String, dynamic>.from(data);
      if (map['fromUserId'] == widget.userID) {
        setState(() => coins = (map['senderCoins'] ?? coins) as int);
      }
      if (map['toUserId'] == widget.userID) {
        setState(() => diamonds = (map['receiverDiamonds'] ?? diamonds) as int);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.purple,
          content: Text('🎁 ${map['giftName']} bheja gaya! (${map['cost']} Coins)'),
          duration: const Duration(seconds: 2),
        ),
      );
    });

    socket.on('game_over', (data) {
      if (!mounted) return;
      final map = Map<String, dynamic>.from(data);
      socket.emit('get_wallet', {'userId': widget.userID});
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('🏆 Match Jeet Gaye!'),
          content: Text('${map['userName']} ne match jeet liya (+500 Coins)!'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
    });

    socket.connect();
  }

  @override
  void dispose() {
    socket.dispose();
    super.dispose();
  }

  List<int> getTokenGridPos(int slot, int tokenIndex, int step) {
    if (step == -1) return homeBases[slot][tokenIndex];
    if (step >= 0 && step <= 50) {
      final globalSpot = (slot * 13 + step) % 52;
      return track[globalSpot];
    }
    if (step >= 51 && step <= 55) {
      return homeStretches[slot][step - 51];
    }
    return [7, 7]; // Center finished
  }

  bool get isMyTurn {
    if (players.isEmpty || turnIndex >= players.length) return false;
    return players[turnIndex]['userId'] == widget.userID;
  }

  void openGiftSheet() {
    final others = players.where((p) => p['userId'] != widget.userID).toList();
    if (others.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gift bhejne ke liye room mein aur player hona zaroori hai!')),
      );
      return;
    }
    final target = others.first;
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F2544),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Gift to ${target['userName']}',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _giftBtn(target['userId'], '🌹 Rose', 50),
                _giftBtn(target['userId'], '🚗 Car', 200),
                _giftBtn(target['userId'], '👑 Crown', 500),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _giftBtn(String toUserId, String name, int cost) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
      onPressed: () {
        Navigator.pop(context);
        socket.emit('send_gift', {
          'roomId': widget.roomID,
          'fromUserId': widget.userID,
          'toUserId': toUserId,
          'giftName': name,
          'cost': cost,
        });
      },
      child: Text('$name\n$cost 🪙', textAlign: TextAlign.center),
    );
  }

  Color _cellBg(int r, int c) {
    // 4 Home corner regions
    if (r < 6 && c < 6) return Colors.red.shade400;
    if (r < 6 && c > 8) return Colors.green.shade400;
    if (r > 8 && c > 8) return const Color(0xFFFBC02D);
    if (r > 8 && c < 6) return Colors.blue.shade400;
    // Center 3x3
    if (r >= 6 && r <= 8 && c >= 6 && c <= 8) return Colors.amber.shade200;
    // Home stretches & start squares
    if ((r == 7 && c >= 1 && c <= 5) || (r == 6 && c == 1)) return Colors.red.shade200;
    if ((c == 7 && r >= 1 && r <= 5) || (r == 1 && c == 8)) return Colors.green.shade200;
    if ((r == 7 && c >= 9 && c <= 13) || (r == 8 && c == 13)) return Colors.yellow.shade200;
    if ((c == 7 && r >= 9 && r <= 13) || (r == 13 && c == 6)) return Colors.blue.shade200;
    return Colors.white;
  }

  bool _isStarCell(int r, int c) {
    return (r == 2 && c == 6) ||
        (r == 6 && c == 12) ||
        (r == 12 && c == 8) ||
        (r == 8 && c == 2);
  }

  Widget buildLudoBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.amber, width: 3),
          color: Colors.white,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellSize = constraints.maxWidth / 15;
            return Stack(
              children: [
                // 15x15 Grid
                Column(
                  children: List.generate(15, (r) {
                    return Row(
                      children: List.generate(15, (c) {
                        return Container(
                          width: cellSize,
                          height: cellSize,
                          decoration: BoxDecoration(
                            color: _cellBg(r, c),
                            border: Border.all(color: Colors.black26, width: 0.5),
                          ),
                          child: _isStarCell(r, c)
                              ? Icon(Icons.star, size: cellSize * 0.65, color: Colors.black54)
                              : (r == 7 && c == 7)
                                  ? Icon(Icons.emoji_events, size: cellSize * 0.8, color: Colors.deepOrange)
                                  : null,
                        );
                      }),
                    );
                  }),
                ),
                // Tokens
                ...players.expand((p) {
                  final slot = p['slot'] as int;
                  final tokens = (p['tokens'] as List).map((e) => e as int).toList();
                  final isPlayerTurn = players.isNotEmpty &&
                      players[turnIndex]['userId'] == p['userId'] &&
                      p['userId'] == widget.userID;

                  return List.generate(4, (tIdx) {
                    final pos = getTokenGridPos(slot, tIdx, tokens[tIdx]);
                    final canTap = isPlayerTurn && phase == 'MOVE' && validTokens.contains(tIdx);
                    final offset = (tIdx - 1.5) * 2.0;

                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      left: pos[1] * cellSize + offset + cellSize * 0.12,
                      top: pos[0] * cellSize + offset + cellSize * 0.12,
                      child: GestureDetector(
                        onTap: canTap
                            ? () => socket.emit('move_token', {
                                  'roomId': widget.roomID,
                                  'userId': widget.userID,
                                  'tokenIndex': tIdx,
                                })
                            : null,
                        child: Container(
                          width: cellSize * 0.76,
                          height: cellSize * 0.76,
                          decoration: BoxDecoration(
                            color: slotColors[slot],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: canTap ? Colors.white : Colors.black87,
                              width: canTap ? 3 : 1.5,
                            ),
                            boxShadow: canTap
                                ? [const BoxShadow(color: Colors.white, blurRadius: 8, spreadRadius: 2)]
                                : [],
                          ),
                        ),
                      ),
                    );
                  });
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPlayerName =
        players.isNotEmpty && turnIndex < players.length ? players[turnIndex]['userName'] : '...';

    return Scaffold(
      backgroundColor: const Color(0xFF141829),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2544),
        foregroundColor: Colors.white,
        title: Text('Room: ${widget.roomID}', style: const TextStyle(fontSize: 16)),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text('🪙$coins  💎$diamonds', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
          IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.amber), onPressed: openGiftSheet),
        ],
      ),
      body: Column(
        children: [
          // Top Mode Switcher (Ludo vs Voice Room - dono live rehte hain!)
          Container(
            color: const Color(0xFF1A1F38),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tabIndex == 0 ? Colors.amber : Colors.white12,
                      foregroundColor: tabIndex == 0 ? Colors.black : Colors.white,
                    ),
                    onPressed: () => setState(() => tabIndex = 0),
                    icon: const Icon(Icons.casino, size: 18),
                    label: const Text('Ludo Board'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tabIndex == 1 ? Colors.greenAccent : Colors.white12,
                      foregroundColor: tabIndex == 1 ? Colors.black : Colors.white,
                    ),
                    onPressed: () => setState(() => tabIndex = 1),
                    icon: const Icon(Icons.mic, size: 18),
                    label: const Text('Voice Seats'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: tabIndex,
              children: [
                // TAB 0: LUDO BOARD
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                        child: Text(
                          !connected
                              ? 'Server connect ho raha hai... (30-50s lag sakte hain)'
                              : 'Players: ${players.length}/4  |  Turn: $currentPlayerName',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
          
