import 'package:flutter/material.dart';
import 'config.dart';

class LudoBoardWidget extends StatelessWidget {
  final List<Map<String, dynamic>> players;
  final int turnIndex;
  final String myUserID;
  final String phase;
  final List<int> validTokens;
  final void Function(int tokenIndex) onTokenTap;

  const LudoBoardWidget({
    super.key,
    required this.players,
    required this.turnIndex,
    required this.myUserID,
    required this.phase,
    required this.validTokens,
    required this.onTokenTap,
  });

  Color _cellBg(int r, int c) {
    if (r < 6 && c < 6) return Colors.red.shade400;
    if (r < 6 && c > 8) return Colors.green.shade400;
    if (r > 8 && c > 8) return const Color(0xFFFBC02D);
    if (r > 8 && c < 6) return Colors.blue.shade400;
    if (r >= 6 && r <= 8 && c >= 6 && c <= 8) return Colors.amber.shade200;
    if ((r == 7 && c >= 1 && c <= 5) || (r == 6 && c == 1)) return Colors.red.shade200;
    if ((c == 7 && r >= 1 && r <= 5) || (r == 1 && c == 8)) return Colors.green.shade200;
    if ((r == 7 && c >= 9 && c <= 13) || (r == 8 && c == 13)) return Colors.yellow.shade200;
    if ((c == 7 && r >= 9 && r <= 13) || (r == 13 && c == 6)) return Colors.blue.shade200;
    return Colors.white;
  }

  bool _isStar(int r, int c) =>
      (r == 2 && c == 6) || (r == 6 && c == 12) || (r == 12 && c == 8) || (r == 8 && c == 2);

  @override
  Widget build(BuildContext context) {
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
            final cell = constraints.maxWidth / 15;
            return Stack(
              children: [
                Column(
                  children: List.generate(15, (r) {
                    return Row(
                      children: List.generate(15, (c) {
                        return Container(
                          width: cell,
                          height: cell,
                          decoration: BoxDecoration(
                            color: _cellBg(r, c),
                            border: Border.all(color: Colors.black26, width: 0.5),
                          ),
                          child: _isStar(r, c)
                              ? Icon(Icons.star, size: cell * 0.65, color: Colors.black54)
                              : (r == 7 && c == 7)
                                  ? Icon(Icons.emoji_events, size: cell * 0.8, color: Colors.deepOrange)
                                  : null,
                        );
                      }),
                    );
                  }),
                ),
                ...players.expand((p) {
                  final slot = p['slot'] as int;
                  final tokens = (p['tokens'] as List).map((e) => e as int).toList();
                  final isMyTurn = players.isNotEmpty &&
                      turnIndex < players.length &&
                      players[turnIndex]['userId'] == p['userId'] &&
                      p['userId'] == myUserID;

                  return List.generate(4, (tIdx) {
                    final pos = getLudoGridPos(slot, tIdx, tokens[tIdx]);
                    final canTap = isMyTurn && phase == 'MOVE' && validTokens.contains(tIdx);
                    final offset = (tIdx - 1.5) * 2.0;

                    return AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      left: pos[1] * cell + offset + cell * 0.12,
                      top: pos[0] * cell + offset + cell * 0.12,
                      child: GestureDetector(
                        onTap: canTap ? () => onTokenTap(tIdx) : null,
                        child: Container(
                          width: cell * 0.76,
                          height: cell * 0.76,
                          decoration: BoxDecoration(
                            color: ludoSlotColors[slot],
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
}
