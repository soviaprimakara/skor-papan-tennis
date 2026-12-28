import 'package:flutter/material.dart';

import 'match.dart';

void main() => runApp(const TenisApp());

// Aturan pertandingan ada di match.dart

class Player {
  Player(this.name, this.club);
  final String name;
  final String club;
}

// ===================== TAMPILAN =====================

const courtGreen = Color(0xFF14533C);
const ballYellow = Color(0xFFD7F205);

class TenisApp extends StatelessWidget {
  const TenisApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Papan Skor Tenis',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: courtGreen),
        home: const HomePage(),
      );
}

String setText(TennisMatch m) =>
    m.s.setScores.map((e) => '${e[0]}-${e[1]}').join(', ');

String statusText(TennisMatch m) {
  final s = m.s;
  if (s.winner != null) return '${m.names[s.winner!]} memenangkan pertandingan';
  if (s.tiebreak) return 'Tie-break';
  final a = s.points[0], b = s.points[1];
  if (a >= 3 && b >= 3) {
    return a == b ? 'Deuce' : 'Advantage ${m.names[a > b ? 0 : 1]}';
  }
  return 'Set ${s.setScores.length + 1}';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final players = <Player>[];
  final history = <TennisMatch>[];
  final nameCtrl = TextEditingController();
  final clubCtrl = TextEditingController();
  TennisMatch? active;
  Player? playerA, playerB;
  int tab = 0;

  @override
  void dispose() {
    nameCtrl.dispose();
    clubCtrl.dispose();
    super.dispose();
  }

  void _message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  void _addPlayer() {
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return _message('Nama pemain wajib diisi');
    if (players.any((p) => p.name.toLowerCase() == name.toLowerCase())) {
      return _message('Nama pemain sudah ada');
    }
    setState(() => players.add(Player(name, clubCtrl.text.trim())));
    nameCtrl.clear();
    clubCtrl.clear();
  }

  Future<void> _openMatch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MatchPage(
          match: active!,
          onSave: () {
            history.insert(0, active!);
            active = null;
          },
        ),
      ),
    );
    setState(() {});
  }

  void _startMatch() {
    if (playerA == null || playerB == null || playerA == playerB) {
      _message('Pilih dua pemain yang berbeda');
      return;
    }
    active = TennisMatch(names: [playerA!.name, playerB!.name]);
    _openMatch();
  }

  Widget _playersTab() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Nama pemain'),
          ),
          TextField(
            controller: clubCtrl,
            decoration: const InputDecoration(labelText: 'Klub / asal'),
          ),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: _addPlayer, child: const Text('Tambah pemain')),
          for (final p in players)
            ListTile(
              leading: const Icon(Icons.person),
              title: Text(p.name),
              subtitle: Text(p.club.isEmpty ? '-' : p.club),
              trailing: IconButton(
                tooltip: 'Hapus pemain',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() {
                  players.remove(p);
                  if (playerA == p) playerA = null;
                  if (playerB == p) playerB = null;
                }),
              ),
            ),
        ],
      );

  Widget _picker(String hint, Player? value, ValueChanged<Player?> onChanged) =>
      DropdownButton<Player>(
        isExpanded: true,
        hint: Text(hint),
        value: value,
        items: [
          for (final p in players)
            DropdownMenuItem(value: p, child: Text(p.name)),
        ],
        onChanged: onChanged,
      );

  Widget _matchTab() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (active != null) ...[
            FilledButton.tonal(
              onPressed: _openMatch,
              child: Text(
                  'Lanjutkan ${active!.names[0]} vs ${active!.names[1]}'),
            ),
            const SizedBox(height: 24),
          ],
          if (players.length < 2)
            const Text('Tambahkan minimal 2 pemain di menu Pemain.'),
          _picker('Pemain A', playerA,
              (v) => setState(() => playerA = v)),
          _picker('Pemain B', playerB, (v) => setState(() => playerB = v)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _startMatch,
            child: const Text('Mulai pertandingan'),
          ),
        ],
      );

  Widget _historyTab() {
    if (history.isEmpty) {
      return const Center(child: Text('Belum ada pertandingan tersimpan.'));
    }
    return ListView(
      children: [
        for (final m in history)
          ExpansionTile(
            title: Text('${m.names[0]} vs ${m.names[1]}'),
            subtitle: Text('Pemenang: ${m.names[m.s.winner!]} '
                '(${setText(m)})'),
            childrenPadding: const EdgeInsets.all(16),
            children: [StatsTable(match: m)],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Papan Skor Tenis')),
        body: [_playersTab(), _matchTab(), _historyTab()][tab],
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.people), label: 'Pemain'),
            NavigationDestination(
                icon: Icon(Icons.sports_tennis), label: 'Tanding'),
            NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          ],
        ),
      );
}

class MatchPage extends StatefulWidget {
  const MatchPage({super.key, required this.match, required this.onSave});
  final TennisMatch match;
  final VoidCallback onSave;

  @override
  State<MatchPage> createState() => _MatchPageState();
}

class _MatchPageState extends State<MatchPage> {
  TennisMatch get m => widget.match;

  Widget _row(int p) {
    const style = TextStyle(color: Colors.white, fontSize: 24);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(m.names[p],
                style: style, overflow: TextOverflow.ellipsis),
          ),
          SizedBox(width: 40, child: Text('${m.s.sets[p]}', style: style)),
          SizedBox(width: 40, child: Text('${m.s.games[p]}', style: style)),
          SizedBox(
            width: 56,
            child: Text(
              m.display(p),
              style: style.copyWith(
                  color: ballYellow,
                  fontSize: 32,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(int p) {
    final over = m.isFinished;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: over ? null : () => setState(() => m.addPoint(p)),
            child: Text('Poin ${m.names[p]}',
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          OutlinedButton(
            onPressed: over ? null : () => setState(() => m.addAce(p)),
            child: const Text('Ace'),
          ),
          // Double fault: poin untuk lawan
          OutlinedButton(
            onPressed: over ? null : () => setState(() => m.addDoubleFault(p)),
            child: const Text('Double fault'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pertandingan')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              color: courtGreen,
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(width: 40, child: _Head('Set')),
                      SizedBox(width: 40, child: _Head('Gim')),
                      SizedBox(width: 56, child: _Head('Poin')),
                    ],
                  ),
                  _row(0),
                  const Divider(color: Colors.white54),
                  _row(1),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(statusText(m),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge),
            if (m.s.setScores.isNotEmpty)
              Text('Hasil set: ${setText(m)}',
                  textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_controls(0), const SizedBox(width: 12), _controls(1)],
            ),
            TextButton.icon(
              onPressed: m.canUndo ? () => setState(m.undo) : null,
              icon: const Icon(Icons.undo),
              label: const Text('Batalkan poin terakhir'),
            ),
            if (m.isFinished)
              FilledButton(
                onPressed: () {
                  widget.onSave();
                  Navigator.pop(context);
                },
                child: const Text('Simpan ke riwayat'),
              ),
            const SizedBox(height: 16),
            StatsTable(match: m),
          ],
        ),
      );
}

class _Head extends StatelessWidget {
  const _Head(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(color: Colors.white70));
}

class StatsTable extends StatelessWidget {
  const StatsTable({super.key, required this.match});
  final TennisMatch match;

  @override
  Widget build(BuildContext context) {
    final s = match.s;
    TableRow row(String label, Object a, Object b) => TableRow(children: [
          for (final cell in [label, '$a', '$b'])
            Padding(padding: const EdgeInsets.all(6), child: Text(cell)),
        ]);

    return Table(
      border: TableBorder.all(color: Colors.black26),
      children: [
        row('Statistik', match.names[0], match.names[1]),
        row('Total poin', s.pointsWon[0], s.pointsWon[1]),
        row('Total gim', s.gamesWon[0], s.gamesWon[1]),
        row('Ace', s.aces[0], s.aces[1]),
        row('Double fault', s.doubleFaults[0], s.doubleFaults[1]),
      ],
    );
  }
}