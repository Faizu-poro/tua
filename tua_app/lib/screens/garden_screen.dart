import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';
import 'library_screen.dart';

class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key, required this.onGoToLibrary});

  final VoidCallback onGoToLibrary;

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> {
  static const List<String> _map = [
    'FFFF..FFFF',
    'F.L....S.F',
    '..........',
    '..PPPPPP..',
    '.FP.J..PF.',
    '..P....P..',
    '..PPPPPP..',
    '.B..WW....',
    'F..WWWW..F',
    'FFFF..FFFF',
  ];

  int _px = 4;
  int _py = 5;
  int _tick = 0;
  Timer? _animTimer;
  Timer? _fishTimer;
  Timer? _biteTimer;

  final AudioPlayer _naturePlayer = AudioPlayer();
  Uint8List? _natureWav;
  bool _musicOn = false;

  String? _dialogText;
  String? _dialogKind; // null | 'pedestal' | 'library'
  String? _fishingState; // null | 'waiting' | 'bite'

  @override
  void initState() {
    super.initState();
    _animTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (mounted) setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    _fishTimer?.cancel();
    _biteTimer?.cancel();
    _naturePlayer.dispose();
    super.dispose();
  }

  /// Synthesizes a gentle 6-second 16-bit PCM WAV loop with soft breeze + pentatonic chimes.
  Uint8List _buildNatureSoundWav() {
    const sampleRate = 22050;
    const durationSec = 6;
    const totalSamples = sampleRate * durationSec;
    final bytes = ByteData(44 + totalSamples * 2);

    // WAV header
    void writeAscii(int offset, String s) {
      for (int i = 0; i < s.length; i++) {
        bytes.setUint8(offset + i, s.codeUnitAt(i));
      }
    }

    writeAscii(0, 'RIFF');
    bytes.setUint32(4, 36 + totalSamples * 2, Endian.little);
    writeAscii(8, 'WAVE');
    writeAscii(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little); // PCM
    bytes.setUint16(20, 1, Endian.little); // Linear PCM
    bytes.setUint16(22, 1, Endian.little); // Mono
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(28, sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);
    writeAscii(36, 'data');
    bytes.setUint32(40, totalSamples * 2, Endian.little);

    final rng = Random(42);
    double breeze = 0.0;
    const notes = [523.25, 659.25, 783.99, 587.33, 440.0, 523.25];

    for (int i = 0; i < totalSamples; i++) {
      final t = i / sampleRate;
      // Soft filtered breeze / stream murmur
      final white = (rng.nextDouble() * 2 - 1) * 0.14;
      breeze = breeze * 0.96 + white * 0.04;
      final swell = 0.55 + 0.45 * sin(2 * pi * t / durationSec);

      // Gentle pentatonic wind chime every 1 second
      final noteIdx = (t.floor()) % notes.length;
      final localT = t - t.floor();
      final env = exp(-localT * 3.4);
      final chime = sin(2 * pi * notes[noteIdx] * t) * 0.14 * env;

      final sample = ((breeze * swell + chime) * 32767).round().clamp(-32768, 32767);
      bytes.setInt16(44 + i * 2, sample, Endian.little);
    }
    return bytes.buffer.asUint8List();
  }

  Future<void> _toggleNatureAudio() async {
    if (_musicOn) {
      await _naturePlayer.stop();
      if (mounted) setState(() => _musicOn = false);
      return;
    }
    _natureWav ??= _buildNatureSoundWav();
    await _naturePlayer.setReleaseMode(ReleaseMode.loop);
    await _naturePlayer.play(BytesSource(_natureWav!, mimeType: 'audio/wav'));
    if (mounted) {
      setState(() => _musicOn = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🌿 Gentle breeze & wind-chime ambience playing')),
      );
    }
  }

  void _move(int dx, int dy) {
    final nx = (_px + dx).clamp(0, 9);
    final ny = (_py + dy).clamp(0, 9);
    if (_map[ny][nx] == 'W') return;
    setState(() {
      _px = nx;
      _py = ny;
      _dialogText = null;
      _dialogKind = null;
    });
  }

  void _back() {
    if (_dialogText != null) {
      setState(() {
        _dialogText = null;
        _dialogKind = null;
      });
    }
  }

  void _interact() {
    if (_fishingState == 'waiting') return;
    if (_fishingState == 'bite') {
      _biteTimer?.cancel();
      _fishingState = null;
      const catches = [
        'a pastel koi 🐟',
        'a glowing river pebble ✨',
        'a tiny paper boat ⛵',
        'a four-leaf clover 🍀',
        'a message in a bottle 💌',
      ];
      final item = catches[Random().nextInt(catches.length)];
      setState(() {
        _dialogKind = null;
        _dialogText = '🎣 Reeled it in! You caught $item!';
      });
      return;
    }

    const dirs = [
      [0, 0],
      [0, -1],
      [0, 1],
      [-1, 0],
      [1, 0],
    ];
    for (final d in dirs) {
      final tx = _px + d[0];
      final ty = _py + d[1];
      if (tx < 0 || ty < 0 || tx >= 10 || ty >= 10) continue;
      final t = _map[ty][tx];
      if (t == 'J') {
        setState(() {
          _dialogKind = 'pedestal';
          _dialogText = '🌺 Vine & Flower Journal Pedestal — Your encrypted journals rest here.';
        });
        return;
      }
      if (t == 'W') {
        _startFishing();
        return;
      }
      if (t == 'S') {
        setState(() {
          _dialogKind = null;
          _dialogText = '🌸 You sit on the wooden swing and sway gently in the breeze.';
        });
        return;
      }
      if (t == 'L') {
        setState(() {
          _dialogKind = 'library';
          _dialogText = '📚 Garden Library — Open a colouring book or read your journals.';
        });
        return;
      }
      if (t == 'B') {
        setState(() {
          _dialogKind = null;
          _dialogText = '🪧 "Welcome to Tua\'s Calm Garden. Breathe slow, you are safe here."';
        });
        return;
      }
    }
    setState(() {
      _dialogKind = null;
      _dialogText = '🌿 Soft grass and waving wildflowers.';
    });
  }

  void _startFishing() {
    setState(() {
      _fishingState = 'waiting';
      _dialogKind = null;
      _dialogText = '🎣 Casting your line... waiting for a nibble...';
    });
    final waitMs = 1100 + Random().nextInt(1000);
    _fishTimer = Timer(Duration(milliseconds: waitMs), () {
      if (!mounted || _fishingState != 'waiting') return;
      setState(() {
        _fishingState = 'bite';
        _dialogText = '❗ Oh! A bite! Press A now!';
      });
      _biteTimer = Timer(const Duration(milliseconds: 1800), () {
        if (!mounted || _fishingState != 'bite') return;
        setState(() {
          _fishingState = null;
          _dialogText = '💧 It swam away softly... cast again anytime.';
        });
      });
    });
  }

  void _openDressUpModal() {
    final state = ref.read(tuaStateProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final av = state.avatar;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dress up your character', style: Theme.of(ctx).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  const Text('Style', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('👕 T-Shirt & Pants'),
                        selected: av.style == 'tshirt_pants',
                        onSelected: (_) {
                          setSheet(() => av.style = 'tshirt_pants');
                          state.notify();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('👗 Dress'),
                        selected: av.style == 'dress',
                        onSelected: (_) {
                          setSheet(() => av.style = 'dress');
                          state.notify();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(av.style == 'dress' ? 'Dress colour' : 'T-Shirt colour',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      const Color(0xFFD9CCF0),
                      const Color(0xFFF7D6DC),
                      const Color(0xFFCFE0CF),
                      const Color(0xFFFFDCC2),
                      const Color(0xFFFFF1B8),
                      const Color(0xFFB8D8EA),
                    ].map((c) {
                      return GestureDetector(
                        onTap: () {
                          setSheet(() => av.topColor = c);
                          state.notify();
                        },
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: c,
                          child: av.topColor == c ? const Icon(Icons.check, size: 14) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  if (av.style == 'tshirt_pants') ...[
                    const SizedBox(height: 10),
                    const Text('Pants colour', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        const Color(0xFF5C5263),
                        const Color(0xFF3B3340),
                        const Color(0xFF7B90A8),
                        const Color(0xFFA68A7B),
                        const Color(0xFF7AA87A),
                      ].map((c) {
                        return GestureDetector(
                          onTap: () {
                            setSheet(() => av.pantsColor = c);
                            state.notify();
                          },
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: c,
                            child: av.pantsColor == c ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text('Cap', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('No Cap'),
                        selected: !av.cap,
                        onSelected: (_) {
                          setSheet(() => av.cap = false);
                          state.notify();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('🧢 Wear Cap'),
                        selected: av.cap,
                        onSelected: (_) {
                          setSheet(() => av.cap = true);
                          state.notify();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Skin tone & Hair', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      const Color(0xFFF9DFC6),
                      const Color(0xFFF2C6A0),
                      const Color(0xFFD69E73),
                      const Color(0xFF9E6B47),
                      const Color(0xFF6B442A),
                    ].map((c) {
                      return GestureDetector(
                        onTap: () {
                          setSheet(() => av.skin = c);
                          state.notify();
                        },
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: c,
                          child: av.skin == c ? const Icon(Icons.check, size: 14) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Bob'),
                        selected: av.hairStyle == 'bob',
                        onSelected: (_) {
                          setSheet(() => av.hairStyle = 'bob');
                          state.notify();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Long Wavy'),
                        selected: av.hairStyle == 'long',
                        onSelected: (_) {
                          setSheet(() => av.hairStyle = 'long');
                          state.notify();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Cozy Bun'),
                        selected: av.hairStyle == 'bun',
                        onSelected: (_) {
                          setSheet(() => av.hairStyle = 'bun');
                          state.notify();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openMakePrettyModal() {
    final state = ref.read(tuaStateProvider);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Personalize your Journal Cover', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [
                TuaColors.blush,
                TuaColors.lavender,
                TuaColors.sage,
                const Color(0xFFFFDCC2),
                const Color(0xFFFFF1B8),
              ].map((c) {
                return GestureDetector(
                  onTap: () {
                    state.journalCoverColor = c;
                    state.notify();
                    Navigator.pop(ctx);
                  },
                  child: CircleAvatar(radius: 18, backgroundColor: c),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calm Garden', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Walk with D-pad · Tap A near objects', style: TextStyle(color: TuaColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: _openDressUpModal,
                icon: const Icon(Icons.checkroom),
                tooltip: 'Dress Up',
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: _toggleNatureAudio,
                style: IconButton.styleFrom(
                  backgroundColor: _musicOn ? TuaColors.sage : null,
                ),
                icon: Icon(_musicOn ? Icons.music_note : Icons.music_off),
                tooltip: 'Nature Sounds & Melody',
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boardSize = constraints.biggest.shortestSide;
                      return GestureDetector(
                        onTapDown: (details) {
                          final tx = ((details.localPosition.dx / boardSize) * 10).floor().clamp(0, 9);
                          final ty = ((details.localPosition.dy / boardSize) * 10).floor().clamp(0, 9);
                          if (_map[ty][tx] != 'W') {
                            setState(() {
                              _px = tx;
                              _py = ty;
                              _dialogText = null;
                              _dialogKind = null;
                            });
                          }
                        },
                        child: CustomPaint(
                          size: Size(boardSize, boardSize),
                          painter: _GardenPainter(
                            map: _map,
                            px: _px,
                            py: _py,
                            tick: _tick,
                            avatar: state.avatar,
                            journalColor: state.journalCoverColor,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_dialogText != null)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: TuaColors.ink, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_dialogText!),
                if (_dialogKind == 'pedestal') ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: widget.onGoToLibrary,
                        child: const Text('📖 Read Journals'),
                      ),
                      FilledButton.tonal(
                        onPressed: _openMakePrettyModal,
                        child: const Text('🎨 Make Pretty'),
                      ),
                    ],
                  ),
                ] else if (_dialogKind == 'library') ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        label: const Text('🌸 Flowers'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ColoringBookScreen(initialTheme: 'flower')),
                        ),
                      ),
                      ActionChip(
                        label: const Text('🦕 Cute Dino'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ColoringBookScreen(initialTheme: 'dino')),
                        ),
                      ),
                      ActionChip(
                        label: const Text('☁️ Cozy Cloud'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const ColoringBookScreen(initialTheme: 'cloud')),
                        ),
                      ),
                      ActionChip(
                        label: const Text('📖 All Journals'),
                        onPressed: widget.onGoToLibrary,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 132,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 0,
                      child: IconButton.filledTonal(
                        onPressed: () => _move(0, -1),
                        icon: const Icon(Icons.keyboard_arrow_up),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      child: IconButton.filledTonal(
                        onPressed: () => _move(0, 1),
                        icon: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      child: IconButton.filledTonal(
                        onPressed: () => _move(-1, 0),
                        icon: const Icon(Icons.keyboard_arrow_left),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: IconButton.filledTonal(
                        onPressed: () => _move(1, 0),
                        icon: const Icon(Icons.keyboard_arrow_right),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  FloatingActionButton.small(
                    heroTag: 'gba_b',
                    onPressed: _back,
                    backgroundColor: TuaColors.lavender,
                    child: const Text('B', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 14),
                  FloatingActionButton(
                    heroTag: 'gba_a',
                    onPressed: _interact,
                    backgroundColor: TuaColors.blush,
                    child: const Text('A', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GardenPainter extends CustomPainter {
  _GardenPainter({
    required this.map,
    required this.px,
    required this.py,
    required this.tick,
    required this.avatar,
    required this.journalColor,
  });

  final List<String> map;
  final int px;
  final int py;
  final int tick;
  final AvatarConfig avatar;
  final Color journalColor;

  void _drawTinyLabel(Canvas canvas, String text, Offset center, double fontSize, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w800),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final tileW = size.width / 10;
    final tileH = size.height / 10;
    final paint = Paint();
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF3E313B)
      ..strokeWidth = 1.6;

    for (int y = 0; y < 10; y++) {
      for (int x = 0; x < 10; x++) {
        final rect = Rect.fromLTWH(x * tileW, y * tileH, tileW, tileH);
        final ch = map[y][x];

        // Grass base
        paint.color = (x + y).isEven ? const Color(0xFFBFE3B4) : const Color(0xFFB5DBA9);
        canvas.drawRect(rect, paint);

        if (ch == 'P') {
          paint.color = const Color(0xFFEBD9C3);
          final rr = RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(6));
          canvas.drawRRect(rr, paint);
          canvas.drawRRect(rr, borderPaint..color = const Color(0xFFCBB69B));
          borderPaint.color = const Color(0xFF3E313B);
        } else if (ch == 'W') {
          paint.color = tick.isEven ? const Color(0xFF9ED0EA) : const Color(0xFF8FC5E3);
          canvas.drawRect(rect, paint);
          // Water ripple line
          paint.color = Colors.white.withValues(alpha: 0.65);
          final shift = (tick % 2 == 0) ? 2.0 : -2.0;
          canvas.drawLine(
            Offset(rect.left + 6 + shift, rect.center.dy),
            Offset(rect.right - 8 + shift, rect.center.dy),
            paint..strokeWidth = 1.5,
          );
          if (x == 4 && y == 8) {
            // Tiny pastel koi swimming
            paint.color = const Color(0xFFF6A58C);
            canvas.drawOval(Rect.fromCenter(center: rect.center.translate(shift, 3), width: 10, height: 5), paint);
          }
        } else if (ch == 'F') {
          final sway = (tick % 2 == 0) ? 1.5 : -1.5;
          paint.color = (x + y).isEven ? TuaColors.blush : TuaColors.lavender;
          final c = rect.center.translate(sway, 0);
          canvas.drawCircle(c, tileW * 0.24, paint);
          canvas.drawCircle(c, tileW * 0.24, borderPaint);
          paint.color = const Color(0xFFFFF1B8);
          canvas.drawCircle(c, tileW * 0.09, paint);
        } else if (ch == 'J') {
          // Vine & flower pedestal with open book
          final ped = RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(6));
          paint.color = const Color(0xFF9A7F64);
          canvas.drawRRect(ped, paint);
          canvas.drawRRect(ped, borderPaint);
          // Vine leaves & flowers
          paint.color = const Color(0xFF6BA368);
          canvas.drawCircle(Offset(rect.left + 6, rect.bottom - 6), 4, paint);
          canvas.drawCircle(Offset(rect.right - 6, rect.bottom - 6), 4, paint);
          paint.color = TuaColors.blush;
          canvas.drawCircle(Offset(rect.left + 6, rect.top + 6), 3.5, paint);
          // Open journal book cover + white pages with lines
          final bookRect = Rect.fromLTWH(rect.left + 5, rect.top + 6, tileW - 10, tileH - 14);
          paint.color = journalColor;
          canvas.drawRect(bookRect, paint);
          canvas.drawRect(bookRect, borderPaint);
          final leftPage = Rect.fromLTWH(bookRect.left + 2, bookRect.top + 2, bookRect.width / 2 - 2.5, bookRect.height - 4);
          final rightPage = Rect.fromLTWH(bookRect.center.dx + 0.5, bookRect.top + 2, bookRect.width / 2 - 2.5, bookRect.height - 4);
          paint.color = Colors.white;
          canvas.drawRect(leftPage, paint);
          canvas.drawRect(rightPage, paint);
          // Tiny writing lines
          final ink = Paint()..color = const Color(0xFF5C4F59)..strokeWidth = 1.0;
          canvas.drawLine(Offset(leftPage.left + 2, leftPage.top + 4), Offset(leftPage.right - 2, leftPage.top + 4), ink);
          canvas.drawLine(Offset(leftPage.left + 2, leftPage.top + 8), Offset(leftPage.right - 3, leftPage.top + 8), ink);
          canvas.drawLine(Offset(rightPage.left + 2, rightPage.top + 4), Offset(rightPage.right - 2, rightPage.top + 4), ink);
          canvas.drawLine(Offset(rightPage.left + 2, rightPage.top + 8), Offset(rightPage.right - 3, rightPage.top + 8), ink);
        } else if (ch == 'L') {
          // Garden Library bookshelf with colourful spines & label
          final shelf = RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(4));
          paint.color = const Color(0xFFA67C52);
          canvas.drawRRect(shelf, paint);
          canvas.drawRRect(shelf, borderPaint);
          // Book spines
          final spines = [TuaColors.blush, TuaColors.lavender, TuaColors.sage, const Color(0xFFFFF1B8)];
          for (int i = 0; i < 4; i++) {
            paint.color = spines[i];
            canvas.drawRect(Rect.fromLTWH(rect.left + 6 + i * 5.5, rect.top + 7, 4.5, 9), paint);
          }
          _drawTinyLabel(canvas, 'LIB', Offset(rect.center.dx, rect.bottom - 8), 7, Colors.white);
        } else if (ch == 'S') {
          // Wooden swing with flower garland
          paint.color = const Color(0xFF7D5A3C);
          canvas.drawRect(Rect.fromLTWH(rect.left + 5, rect.top + 4, 4, tileH - 8), paint);
          canvas.drawRect(Rect.fromLTWH(rect.right - 9, rect.top + 4, 4, tileH - 8), paint);
          canvas.drawRect(Rect.fromLTWH(rect.left + 4, rect.top + 4, tileW - 8, 4), paint);
          paint.color = const Color(0xFFC89F72);
          final seat = Rect.fromLTWH(rect.left + 7, rect.center.dy + 2, tileW - 14, 6);
          canvas.drawRect(seat, paint);
          canvas.drawRect(seat, borderPaint);
          paint.color = TuaColors.blush;
          canvas.drawCircle(Offset(rect.center.dx, rect.top + 6), 3, paint);
        } else if (ch == 'B') {
          // Wooden signboard with "TUA" written on it
          paint.color = const Color(0xFF6D482E);
          canvas.drawRect(Rect.fromLTWH(rect.center.dx - 2, rect.center.dy, 4, tileH * 0.4), paint);
          final board = RRect.fromRectAndRadius(Rect.fromLTWH(rect.left + 3, rect.top + 4, tileW - 6, tileH * 0.56), const Radius.circular(4));
          paint.color = const Color(0xFFD8B288);
          canvas.drawRRect(board, paint);
          canvas.drawRRect(board, borderPaint);
          _drawTinyLabel(canvas, 'TUA', board.center, 7.5, const Color(0xFF3E313B));
        }
      }
    }

    // Draw character sprite at (px, py) with eyes, blush & crisp borders
    final cx = (px + 0.5) * tileW;
    final cy = (py + 0.5) * tileH;

    // Shadow
    paint.color = Colors.black26;
    canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy + tileH * 0.34), width: tileW * 0.55, height: 6), paint);

    // Outfit
    if (avatar.style == 'dress') {
      final dress = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + tileH * 0.14), width: tileW * 0.5, height: tileH * 0.42),
        const Radius.circular(6),
      );
      paint.color = avatar.topColor;
      canvas.drawRRect(dress, paint);
      canvas.drawRRect(dress, borderPaint);
    } else {
      final pants = Rect.fromCenter(center: Offset(cx, cy + tileH * 0.24), width: tileW * 0.36, height: tileH * 0.22);
      paint.color = avatar.pantsColor;
      canvas.drawRect(pants, paint);
      canvas.drawRect(pants, borderPaint);
      final top = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + tileH * 0.06), width: tileW * 0.44, height: tileH * 0.22),
        const Radius.circular(4),
      );
      paint.color = avatar.topColor;
      canvas.drawRRect(top, paint);
      canvas.drawRRect(top, borderPaint);
    }

    // Back hair
    paint.color = avatar.hair;
    if (avatar.hairStyle == 'long') {
      final backHair = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - tileH * 0.10), width: tileW * 0.56, height: tileH * 0.46),
        const Radius.circular(10),
      );
      canvas.drawRRect(backHair, paint);
      canvas.drawRRect(backHair, borderPaint);
    } else if (avatar.hairStyle == 'bun') {
      canvas.drawCircle(Offset(cx, cy - tileH * 0.38), tileW * 0.16, paint);
      canvas.drawCircle(Offset(cx, cy - tileH * 0.38), tileW * 0.16, borderPaint);
    }

    // Face
    final faceCenter = Offset(cx, cy - tileH * 0.16);
    paint.color = avatar.skin;
    canvas.drawCircle(faceCenter, tileW * 0.23, paint);
    canvas.drawCircle(faceCenter, tileW * 0.23, borderPaint);

    // Eyes + Blush cheeks
    paint.color = const Color(0xFF2D232E);
    canvas.drawCircle(faceCenter.translate(-tileW * 0.08, tileH * 0.02), 1.8, paint);
    canvas.drawCircle(faceCenter.translate(tileW * 0.08, tileH * 0.02), 1.8, paint);
    paint.color = const Color(0xFFF39BB0).withValues(alpha: 0.75);
    canvas.drawCircle(faceCenter.translate(-tileW * 0.13, tileH * 0.06), 2.0, paint);
    canvas.drawCircle(faceCenter.translate(tileW * 0.13, tileH * 0.06), 2.0, paint);

    // Hair bangs or Cap
    if (avatar.cap) {
      paint.color = avatar.capColor;
      final capRect = Rect.fromCenter(center: Offset(cx, cy - tileH * 0.22), width: tileW * 0.5, height: tileH * 0.34);
      canvas.drawArc(capRect, pi, pi, true, paint);
      canvas.drawArc(capRect, pi, pi, true, borderPaint);
    } else {
      paint.color = avatar.hair;
      final hairRect = Rect.fromCenter(center: Offset(cx, cy - tileH * 0.21), width: tileW * 0.48, height: tileH * 0.28);
      canvas.drawArc(hairRect, pi, pi, true, paint);
      canvas.drawArc(hairRect, pi, pi, true, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GardenPainter oldDelegate) => true;
}
