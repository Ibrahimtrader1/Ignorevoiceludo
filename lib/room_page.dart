import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:zego_uikit_prebuilt_live_audio_room/zego_uikit_prebuilt_live_audio_room.dart';
import 'config.dart';
import 'ludo_board.dart';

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
  int tabIndex = 0;
  bool connected = false;
  int coins = 1000;
  int diamonds = 0;
  List<Map<String, dynamic>> players = [];
  int turnIndex = 0;
  String phase = 'WAITING';
  int lastDice = 0;
  List<int> validTokens = [];

  @override
  void initState() {
    super.initState();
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
      if (mounted) setState(() => connected = false);
    });

    socket.on('wallet_update', (data) {
      if (!mounted) return;
      final m = Map<String, dynamic>.from(data);
      setState(() {
        coins = (m['coins'] ?? coins) as int;
        diamonds = (m['diamonds'] ?? diamonds) as int;
      });
    });

    socket.on('game_state', (data) {
      if (!mounted) return;
      final m = Map<String, dynamic>.from(data);
      setState(() {
        players = (m['players'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
        turnIndex = (m['turnIndex'] ?? 0) as int;
        phase = (m['phase'] ?? 'WAITING') as String;
        lastDice = (m['lastDice'] ?? 0) as int;
        validTokens = ((m['validTokens'] ?? []) as List).map((e) => e as int).toList();
      });
    });

    socket.on('dice_rolled', (data) {
      if (!mounted) return;
      final m = Map<String, dynamic>.from(data);
      setState(() {
        lastDice = (m['dice'] ?? 0) as int;
        validTokens = ((m['validTokens'] ?? []) as List).map((e) => e as int).toList();
      });
    });

    socket.on('gift_received', (data) {
      if (!mounted) return;
      final m = Map<String, dynamic>.from(data);
      if (m['fromUserId'] == widget.userID) {
        setState(() => coins = (m['senderCoins'] ?? coins) as int);
      }
      if (m['toUserId'] == widget.userID) {
        setState(() => diamonds = (m['receiverDiamonds'] ?? diamonds) as int);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.purple,
          content: Text('🎁 ${m['giftName']} bheja gaya! (${m['cost']} Coins)'),
          duration: const Duration(seconds: 2),
        ),
      );
    });

    socket.on('game_over', (data) {
      if (!mounted) return;
      final m = Map<String, dynamic>.from(data);
      socket.emit('get_wallet', {'userId': widget.userID});
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('🏆 Match Jeet Gaye!'),
          content: Text('${m['userName']} ne match jeet liya (+500 Coins)!'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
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

  bool get isMyTurn =>
      players.isNotEmpty && turnIndex < players.length && players[turnIndex]['userId'] == widget.userID;

  void openGiftSheet() {
    final others = players.where((p) => p['userId'] != widget.userID).toList();
    if (others.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gift ke liye room mein aur player hona zaroori hai!')),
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
            Text('Gift to ${target['userName']}',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    final turnName = players.isNotEmpty && turnIndex < players.length ? players[turnIndex]['userName'] : '...';

    return Scaffold(
      backgroundColor: const Color(0xFF141829),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2544),
        foregroundColor: Colors.white,
        title: Text('Room: ${widget.roomID}', style: const TextStyle(fontSize: 16)),
        actions: [
          Center(child: Text('🪙$coins  💎$diamonds  ', style: const TextStyle(fontWeight: FontWeight.bold))),
          IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.amber), onPressed: openGiftSheet),
        ],
      ),
      body: Column(
        children: [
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
                SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          !connected
                              ? 'Server connect ho raha hai... (30-50s lag sakte hain)'
                              : 'Players: ${players.length}/4  |  Turn: $turnName',
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: players.map((p) {
                          final slot = p['slot'] as int;
                          return Chip(
                            backgroundColor: ludoSlotColors[slot].withValues(alpha: 0.25),
                            label: Text('${p['userName']}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                            avatar: CircleAvatar(backgroundColor: ludoSlotColors[slot]),
                          );
                        }).toList(),
                      ),
                      LudoBoardWidget(
                        players: players,
                        turnIndex: turnIndex,
                        myUserID: widget.userID,
                        phase: phase,
                        validTokens: validTokens,
                        onTokenTap: (tIdx) => socket.emit('move_token', {
                          'roomId': widget.roomID,
                          'userId': widget.userID,
                          'tokenIndex': tIdx,
                        }),
                      ),
                      const SizedBox(height: 8),
                      if (phase == 'WAITING')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          onPressed: players.length >= 2
                              ? () => socket.emit('start_ludo', {'roomId': widget.roomID})
                              : null,
                          child: Text(players.length < 2
                              ? 'Kam az kam 2 players join karein (${players.length}/2)'
                              : 'Start Ludo Match!'),
                        )
                      else if (phase != 'FINISHED')
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isMyTurn && phase == 'ROLL' ? Colors.amber : Colors.grey,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: (isMyTurn && phase == 'ROLL')
                                  ? () => socket.emit('roll_dice', {'roomId': widget.roomID, 'userId': widget.userID})
                                  : null,
                              icon: const Icon(Icons.casino),
                              label: Text(
                                lastDice > 0
                                    ? (isMyTurn && phase == 'MOVE'
                                        ? 'Dice: $lastDice — Chamakti Goti Dabaein!'
                                        : 'Last Dice: $lastDice ($turnName)')
                                    : (isMyTurn ? '🎲 Roll Dice (Aapki Baari)' : '$turnName ki baari...'),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                ZegoUIKitPrebuiltLiveAudioRoom(
                  appID: zegoAppID,
                  appSign: zegoAppSign,
                  userID: widget.userID,
                  userName: widget.userName,
                  roomID: widget.roomID,
                  config: widget.isHost
                      ? ZegoUIKitPrebuiltLiveAudioRoomConfig.host()
                      : ZegoUIKitPrebuiltLiveAudioRoomConfig.audience(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
