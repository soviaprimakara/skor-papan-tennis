/// Kondisi pertandingan pada satu saat. Disalin setiap kali ada poin baru
/// supaya tombol "batal poin terakhir" bisa mengembalikan kondisi sebelumnya.
class MatchState {
  List<int> points;
  List<int> games;
  List<int> sets;
  List<int> pointsWon;
  List<int> gamesWon;
  List<int> aces;
  List<int> doubleFaults;
  List<List<int>> setScores;
  List<String> log;
  bool tiebreak;
  int? winner;

  MatchState()
      : points = [0, 0],
        games = [0, 0],
        sets = [0, 0],
        pointsWon = [0, 0],
        gamesWon = [0, 0],
        aces = [0, 0],
        doubleFaults = [0, 0],
        setScores = [],
        log = [],
        tiebreak = false,
        winner = null;

  MatchState._copy(MatchState o)
      : points = [...o.points],
        games = [...o.games],
        sets = [...o.sets],
        pointsWon = [...o.pointsWon],
        gamesWon = [...o.gamesWon],
        aces = [...o.aces],
        doubleFaults = [...o.doubleFaults],
        setScores = o.setScores.map((e) => [...e]).toList(),
        log = [...o.log],
        tiebreak = o.tiebreak,
        winner = o.winner;

  MatchState copy() => MatchState._copy(this);
}

/// Aturan pertandingan tenis (best of 3 set).
class TennisMatch {
  final List<String> names;
  final int setsToWin;

  MatchState s = MatchState();
  final List<MatchState> _undo = [];

  TennisMatch({required this.names, this.setsToWin = 2});

  bool get isFinished => s.winner != null;
  bool get canUndo => _undo.isNotEmpty;

  /// Pemain [p] (0 atau 1) memenangkan satu poin.
  void addPoint(int p) {
    if (isFinished) return;
    _save();
    _score(p);
  }

  /// Ace: poin untuk pemain [p], dan statistik ace bertambah.
  void addAce(int p) {
    if (isFinished) return;
    _save();
    s.aces[p]++;
    _score(p);
  }

  /// Double fault oleh pemain [p]: poin diberikan ke lawan.
  void addDoubleFault(int p) {
    if (isFinished) return;
    _save();
    s.doubleFaults[p]++;
    _score(1 - p);
  }

  /// Batalkan poin terakhir. Mengembalikan false jika belum ada poin.
  bool undo() {
    if (_undo.isEmpty) return false;
    s = _undo.removeLast();
    return true;
  }

  void _save() => _undo.add(s.copy());

  void _score(int p) {
    final o = 1 - p;
    s.points[p]++;
    s.pointsWon[p]++;

    // Game: minimal 4 poin (tie-break: 7 poin) dan unggul 2 poin.
    final need = s.tiebreak ? 7 : 4;
    if (s.points[p] >= need && s.points[p] - s.points[o] >= 2) {
      _winGame(p);
    }
  }

  void _winGame(int p) {
    final o = 1 - p;
    final wasTiebreak = s.tiebreak;

    s.games[p]++;
    s.gamesWon[p]++;
    s.points = [0, 0];
    s.log.add('Set ${s.setScores.length + 1}: '
        '${wasTiebreak ? 'tie-break' : 'game'} dimenangkan ${names[p]} '
        '(${s.games[0]}-${s.games[1]})');

    if (wasTiebreak) {
      _winSet(p);
    } else if (s.games[p] >= 6 && s.games[p] - s.games[o] >= 2) {
      _winSet(p);
    } else if (s.games[0] == 6 && s.games[1] == 6) {
      s.tiebreak = true;
    }
  }

  void _winSet(int p) {
    s.setScores.add([s.games[0], s.games[1]]);
    s.sets[p]++;
    s.log.add('Set ${s.setScores.length} dimenangkan ${names[p]} '
        '(${s.games[0]}-${s.games[1]})');
    s.games = [0, 0];
    s.tiebreak = false;

    if (s.sets[p] >= setsToWin) {
      s.winner = p;
      s.log.add('Pertandingan dimenangkan ${names[p]}');
    }
  }

  /// Teks poin yang ditampilkan: 0, 15, 30, 40, AD (atau angka biasa saat tie-break).
  String display(int p) {
    if (s.tiebreak) return '${s.points[p]}';
    final o = 1 - p;
    if (s.points[p] >= 3 && s.points[o] >= 3) {
      if (s.points[p] == s.points[o]) return '40';
      return s.points[p] > s.points[o] ? 'AD' : '40';
    }
    const label = ['0', '15', '30', '40'];
    return label[s.points[p].clamp(0, 3)];
  }
}