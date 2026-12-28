import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ScoreBoard(),
    ));

// ===== Logika skor =====
class TennisMatch {
  List<int> points = [0, 0];
  List<int> games = [0, 0];
  List<List<int>> sets = [];
  bool tiebreak = false;

  void addPoint(int p) {
    final o = 1 - p;
    points[p]++;

    final need = tiebreak ? 7 : 4;
    if (points[p] >= need && points[p] - points[o] >= 2) {
      _winGame(p);
    }
  }

  void _winGame(int p) {
    games[p]++;
    points = [0, 0];

    final o = 1 - p;
    if (tiebreak) {
      _winSet();
    } else if (games[p] >= 6 && games[p] - games[o] >= 2) {
      _winSet();
    } else if (games[0] == 6 && games[1] == 6) {
      tiebreak = true;
    }
  }

  void _winSet() {
    sets.add([...games]);
    games = [0, 0];
    tiebreak = false;
  }

  String display(int p) {
    if (tiebreak) return '${points[p]}';
    final o = 1 - p;
    if (points[p] >= 3 && points[o] >= 3) {
      if (points[p] == points[o]) return '40';
      return points[p] > points[o] ? 'AD' : '40';
    }
    const label = ['0', '15', '30', '40'];
    return label[points[p].clamp(0, 3)];
  }
}

// ===== Tampilan =====
class ScoreBoard extends StatefulWidget {
  const ScoreBoard({super.key});
  @override
  State<ScoreBoard> createState() => _ScoreBoardState();
}

class _ScoreBoardState extends State<ScoreBoard> {
  final match = TennisMatch();
  final names = ['Pemain 1', 'Pemain 2'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Papan Skor Tenis')),
      body: Column(
        children: [
          for (int i = 0; i < 2; i++)
            Expanded(
              child: InkWell(
                onTap: () => setState(() => match.addPoint(i)),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(names[i], style: const TextStyle(fontSize: 22)),
                      Text(match.display(i),
                          style: const TextStyle(fontSize: 72)),
                      Text('Game: ${match.games[i]}'),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}