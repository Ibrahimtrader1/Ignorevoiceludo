import 'package:flutter/material.dart';

// ============== YAHAN APNI DETAILS DALEIN ==============
const int zegoAppID = 141786225; // Apna ZEGOCLOUD AppID
const String zegoAppSign = '55c0a0492f098456cd0fa1a1223907f0224f118f89a6bfbd809f124583c02572'; // Apna ZEGOCLOUD AppSign
const String serverUrl = 'https://voice-ludo-server.onrender.com'; // Apna Render URL
// =====================================================

const List<List<int>> ludoTrack = [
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

const List<List<List<int>>> ludoHomeBases = [
  [[1, 1], [1, 4], [4, 1], [4, 4]],
  [[1, 10], [1, 13], [4, 10], [4, 13]],
  [[10, 10], [10, 13], [13, 10], [13, 13]],
  [[10, 1], [10, 4], [13, 1], [13, 4]],
];

const List<List<List<int>>> ludoHomeStretches = [
  [[7, 1], [7, 2], [7, 3], [7, 4], [7, 5]],
  [[1, 7], [2, 7], [3, 7], [4, 7], [5, 7]],
  [[7, 13], [7, 12], [7, 11], [7, 10], [7, 9]],
  [[13, 7], [12, 7], [11, 7], [10, 7], [9, 7]],
];

const List<Color> ludoSlotColors = [
  Colors.red,
  Colors.green,
  Color(0xFFE0A800),
  Colors.blue,
];

List<int> getLudoGridPos(int slot, int tokenIndex, int step) {
  if (step == -1) return ludoHomeBases[slot][tokenIndex];
  if (step >= 0 && step <= 50) return ludoTrack[(slot * 13 + step) % 52];
  if (step >= 51 && step <= 55) return ludoHomeStretches[slot][step - 51];
  return [7, 7];
}
