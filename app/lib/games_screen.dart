// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

const _ink = Color(0xFF16444D);
const _teal = Color(0xFF7FC8CC);
const _mist = Color(0xFFEAF4F5);
const _amber = Color(0xFFF5C96B);

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.gameName, required this.onFinish});
  final String gameName;
  final VoidCallback onFinish;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _random = Random();
  final _grid = <int>[1, 0, 3, 0, 0, 4, 0, 2, 2, 0, 4, 0, 0, 3, 0, 1];
  final _cards = <int>[1, 2, 3, 4, 1, 2, 3, 4];
  final _opened = <int>{};
  final _matched = <int>{};
  final _path = <int>{};
  final _letters = <String>['M', 'I', 'N', 'D', 'A', 'R', 'E', 'S', 'T'];
  late List<int> _sequence;
  late int _odd;
  late int _symbol;
  List<int> _stream = <int>[3, 1, 4, 2];
  int _cell = 1, _glow = -1, _step = 0, _round = 1, _score = 0;
  int _trailStep = 1, _wordStep = 0, _breathCycles = 0;
  bool _busy = false, _quickVisible = true, _done = false, _breathing = false;
  String _note = 'Ready when you are.';
  Timer? _mismatch;
  Timer? _quickTimer;

  String get _name => widget.gameName.toLowerCase();
  bool get _daily => _name == 'daily grid';
  bool get _rule => _name == 'rule grid';
  bool get _trail => _name == 'trail link';
  bool get _tile => _name == 'tile fit';
  bool get _sort => _name == 'sort streams';
  bool get _pair => _name == 'pair match';
  bool get _pulse => _name == 'pattern pulse' || _name == 'echo stones';
  bool get _word => _name == 'word trail';
  bool get _color => _name == 'color clash' || _name == 'grid glow';
  bool get _quick => _name == 'quick look';
  bool get _calm => _name == 'breath orb' || _name == 'sand trace';

  @override
  void initState() {
    super.initState();
    _cards.shuffle(_random);
    _sequence = List<int>.generate(3, (_) => _random.nextInt(9));
    _odd = _random.nextInt(9);
    _symbol = _random.nextInt(4);
    if (_quick) {
      _quickTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _quickVisible = false);
      });
    }
  }

  @override
  void dispose() {
    _mismatch?.cancel();
    _quickTimer?.cancel();
    super.dispose();
  }

  String get _heading => _daily ? 'Complete the 4 × 4 grid'
      : _rule ? 'Find the missing number'
      : _trail ? 'Connect the numbered trail'
      : _tile ? 'Fit the missing shape'
      : _sort ? 'Sort the stream'
      : _pair ? 'Find matching pairs'
      : _pulse ? 'Watch, then repeat'
      : _word ? 'Trace the hidden word'
      : _color ? 'Spot the different tile'
      : _quick ? 'Remember the symbol'
      : 'A moment of calm';

  String get _hint => _daily ? 'Each row, column and 2 × 2 box needs 1–4.'
      : _rule ? 'Choose the number that completes the pattern.'
      : _trail ? 'Tap 1 through 6 in order.'
      : _tile ? 'Choose the shape that completes the sequence.'
      : _sort ? 'Tap the numbers from smallest to largest.'
      : _pair ? 'Turn over two tiles and remember their positions.'
      : _pulse ? 'Watch the glowing tiles, then repeat the sequence.'
      : _word ? 'Tap letters in order to spell MIND.'
      : _color ? 'Find the slightly lighter tile.'
      : _quick ? 'Remember the symbol, then choose it below.'
      : 'Follow the breathing circle at your own pace.';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.gameName),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Exit'))],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Round $_round of 5     Score $_score'),
              const SizedBox(height: 8),
              Text(_heading, style: Theme.of(context).textTheme.headlineMedium),
              Text(_hint),
              const SizedBox(height: 10),
              Text(_note, style: const TextStyle(color: _ink, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Expanded(child: _done ? _finish() : _board()),
              if (_daily) _numberPad(),
              if (_pulse) FilledButton(onPressed: _busy ? null : _showSequence, child: const Text('Show sequence')),
              if (_quick && !_quickVisible) _symbolChoices(),
              if (_calm) FilledButton(onPressed: _breathe, child: Text(_breathing ? 'Pause breathing' : 'Begin breathing')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tileCell(String label, Color color, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _ink),
        ),
        child: Center(child: Text(label, style: const TextStyle(fontSize: 25, color: _ink, fontWeight: FontWeight.bold))),
      ),
    );
  }

  Widget _choice(String label, VoidCallback action) {
    return FilledButton(
      onPressed: action,
      style: FilledButton.styleFrom(backgroundColor: _ink),
      child: Text(label, style: const TextStyle(fontSize: 20)),
    );
  }

  Widget _board() {
    if (_daily) {
      return GridView.count(
        crossAxisCount: 4,
        children: List<Widget>.generate(16, (i) {
          final fixed = <int>[0, 2, 5, 7, 8, 10, 13, 15].contains(i);
          return _tileCell(_grid[i] == 0 ? '' : '${_grid[i]}',
              _cell == i ? _teal : Colors.white,
              fixed ? () {} : () => setState(() => _cell = i));
        }),
      );
    }
    if (_rule) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('2   4   6\n3   6   9\n4   8   ?', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, height: 1.7)),
        Wrap(spacing: 8, children: [10, 11, 12, 14].map((v) => _choice('$v', () =>
          v == 12 ? _advance('Pattern solved!') : _wrong('Try the same multiplier.'))).toList()),
      ]));
    }
    if (_trail) {
      return GridView.count(
        crossAxisCount: 3,
        children: List<Widget>.generate(9, (i) => _tileCell(
          i < 6 ? '${i + 1}' : '·', _path.contains(i) ? _amber : _mist, () {
            if (i + 1 == _trailStep) {
              setState(() { _path.add(i); _trailStep++; _score += 5; _note = 'Connected.'; });
              if (_trailStep == 7) _advance('Trail connected!');
            } else { _wrong('Follow the numbers in order.'); }
          })),
      );
    }
    if (_tile) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('▲   ▲   ●   ▲   ▲   ?', style: TextStyle(fontSize: 26)),
        Wrap(spacing: 10, children: [
          _choice('▲', () => _wrong('Look at the alternating shape.')),
          _choice('●', () => _advance('Shape fitted!')),
          _choice('■', () => _wrong('Try again.')),
        ]),
      ]));
    }
    if (_sort) {
      return Center(child: Wrap(spacing: 12, children: _stream.map((v) =>
        _choice('$v', () {
          if (v == _path.length + 1) {
            setState(() { _path.add(v); _stream.remove(v); _score += 5; });
            if (_stream.isEmpty) _advance('Stream sorted!');
          } else { _wrong('Start with the smallest number.'); }
        })).toList()));
    }
    if (_pair) {
      return GridView.count(
        crossAxisCount: 4,
        children: List<Widget>.generate(8, (i) => _tileCell(
          _opened.contains(i) || _matched.contains(i) ? const ['☀', '☾', '✿', '◆'][0] == '' ? '' : ['☀', '☾', '✿', '◆'][_cards[i] - 1] : '?',
          _matched.contains(i) ? _mist : (_opened.contains(i) ? _amber : Colors.white),
          () => _flip(i))),
      );
    }
    if (_pulse) {
      return GridView.count(
        crossAxisCount: 3,
        children: List<Widget>.generate(9, (i) => _tileCell('✦', _glow == i ? _amber : _mist, () => _tapSequence(i))),
      );
    }
    if (_word) {
      return GridView.count(
        crossAxisCount: 3,
        children: List<Widget>.generate(9, (i) => _tileCell(_letters[i], _path.contains(i) ? _amber : _mist, () {
          if (i == _wordStep) {
            setState(() { _path.add(i); _wordStep++; _score += 5; });
            if (_wordStep == 4) _advance('You found MIND!');
          } else { _wrong('Follow M-I-N-D.'); }
        })),
      );
    }
    if (_color) {
      return GridView.count(
        crossAxisCount: 3,
        children: List<Widget>.generate(9, (i) => _tileCell('', i == _odd ? const Color(0xFF9ACFC7) : const Color(0xFF68B7AE),
          () => i == _odd ? _advance('Sharp eyes!') : _wrong('Find the lighter tile.'))),
      );
    }
    if (_quick) {
      return Center(child: Text(_quickVisible ? const ['☀', '☾', '✿', '◆'][0] == '' ? '' : ['☀', '☾', '✿', '◆'][_symbol] : 'Choose below',
        style: const TextStyle(fontSize: 76)));
    }
    if (_calm) {
      return Center(child: AnimatedContainer(
        duration: const Duration(seconds: 2),
        width: _breathing ? 230 : 150,
        height: _breathing ? 230 : 150,
        decoration: BoxDecoration(shape: BoxShape.circle, color: _teal.withOpacity(.2), border: Border.all(color: _teal, width: 3)),
        child: Center(child: Text(_breathing ? 'Breathe in' : 'Breathe out', style: const TextStyle(color: _ink))),
      ));
    }
    return const SizedBox.shrink();
  }

  Widget _numberPad() => Row(children: List<Widget>.generate(4, (i) =>
    Expanded(child: Padding(padding: const EdgeInsets.all(3), child: FilledButton(
      onPressed: _grid[_cell] == 0 ? () => _enter(i + 1) : null,
      child: Text('${i + 1}'))))));

  void _enter(int value) {
    setState(() => _grid[_cell] = value);
    if (_grid.every((v) => v > 0)) {
      if (_validGrid()) {
        setState(() { _score = 100; _done = true; _note = 'Grid solved!'; });
      } else {
        setState(() { _grid[_cell] = 0; _note = 'That breaks a row, column or box.'; });
      }
    } else {
      setState(() { _cell = _grid.indexWhere((v) => v == 0); _note = 'Good move.'; });
    }
  }

  bool _validGrid() {
    for (var r = 0; r < 4; r++) {
      if ({_grid[r * 4], _grid[r * 4 + 1], _grid[r * 4 + 2], _grid[r * 4 + 3]}.length != 4) return false;
    }
    for (var c = 0; c < 4; c++) {
      if ({_grid[c], _grid[c + 4], _grid[c + 8], _grid[c + 12]}.length != 4) return false;
    }
    for (final r in [0, 2]) {
      for (final c in [0, 2]) {
        final box = <int>{};
        for (var y = 0; y < 2; y++) {
          for (var x = 0; x < 2; x++) { box.add(_grid[(r + y) * 4 + c + x]); }
        }
        if (box.length != 4) return false;
      }
    }
    return true;
  }

  void _wrong(String message) => setState(() => _note = message);

  void _advance(String message) {
    setState(() { _score += 10; _note = message; });
    if (_round >= 5) { setState(() => _done = true); return; }
    setState(() {
      _round++;
      _path.clear();
      _trailStep = 1;
      _wordStep = 0;
      _stream = <int>[1, 2, 3, 4]..shuffle(_random);
      _odd = _random.nextInt(9);
      _symbol = _random.nextInt(4);
      if (_pair) { _opened.clear(); _matched.clear(); _cards.shuffle(_random); }
      if (_pulse) { _step = 0; _sequence = List<int>.generate(_round + 2, (_) => _random.nextInt(9)); }
    });
  }

  Future<void> _showSequence() async {
    setState(() { _busy = true; _step = 0; _note = 'Watch carefully…'; });
    _sequence = List<int>.generate(_round + 2, (_) => _random.nextInt(9));
    await Future<void>.delayed(const Duration(milliseconds: 350));
    for (final value in _sequence) {
      if (!mounted) return;
      setState(() => _glow = value);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _glow = -1);
      await Future<void>.delayed(const Duration(milliseconds: 220));
    }
    if (mounted) setState(() { _busy = false; _note = 'Your turn. Repeat it.'; });
  }

  void _tapSequence(int value) {
    if (_busy || _done) return;
    if (_sequence[_step] != value) {
      setState(() { _step = 0; _note = 'Not quite. Watch again.'; });
      return;
    }
    _step++;
    if (_step == _sequence.length) _advance('Perfect sequence!');
  }

  void _flip(int index) {
    if (_opened.contains(index) || _matched.contains(index) || _opened.length == 2) return;
    setState(() => _opened.add(index));
    if (_opened.length == 2) {
      final pair = _opened.toList();
      if (_cards[pair[0]] == _cards[pair[1]]) {
        setState(() { _matched.addAll(pair); _opened.clear(); _score += 10; });
        if (_matched.length == 8) _advance('All pairs found!');
      } else {
        _mismatch?.cancel();
        _mismatch = Timer(const Duration(milliseconds: 750), () {
          if (mounted) setState(() => _opened.clear());
        });
      }
    }
  }

  Widget _symbolChoices() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    children: List<Widget>.generate(4, (i) => _choice(['☀', '☾', '✿', '◆'][i],
      () => i == _symbol ? _advance('Great memory!') : _wrong('Try to recall the symbol.'))),
  );

  void _breathe() {
    if (_breathing) {
      setState(() { _breathing = false; _note = 'Take your time.'; });
      return;
    }
    setState(() { _breathing = true; _breathCycles++; _score += 2; _note = 'Breathe in slowly, then breathe out.'; });
    if (_breathCycles >= 5) { _breathCycles = 0; _advance('Five mindful breaths complete!'); }
  }

  Widget _finish() => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.stars_rounded, size: 72, color: _amber),
      const Text('Lovely work!', style: TextStyle(fontSize: 28, color: _ink, fontWeight: FontWeight.bold)),
      Text('Final score: $_score'),
      FilledButton(onPressed: () { widget.onFinish(); Navigator.pop(context); }, child: const Text('Finish session')),
    ],
  ));
}
