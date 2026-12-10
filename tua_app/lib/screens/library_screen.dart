import 'dart:io';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String _query = '';
  String _moodFilter = 'all';
  final AudioPlayer _player = AudioPlayer();
  String? _playingEntryId;

  @override
  void initState() {
    super.initState();
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _playingEntryId = null);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleVoicePlay(JournalEntryModel entry) async {
    if (entry.voiceFilePath == null) return;
    if (_playingEntryId == entry.id) {
      await _player.stop();
      if (mounted) setState(() => _playingEntryId = null);
    } else {
      await _player.stop();
      await _player.play(DeviceFileSource(entry.voiceFilePath!));
      if (mounted) setState(() => _playingEntryId = entry.id);
    }
  }

  Future<void> _confirmDeleteEntry(JournalEntryModel entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this entry?'),
        content: Text(
          entry.isVoiceNote
              ? 'This journal entry and its voice recording will be permanently deleted from your device. This can\'t be undone.'
              : 'This journal entry will be permanently deleted from your device. This can\'t be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade400, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    if (_playingEntryId == entry.id) {
      await _player.stop();
      _playingEntryId = null;
    }
    ref.read(tuaStateProvider).deleteEntry(entry.id);

    // Also remove the recorded audio file so nothing is left behind.
    final path = entry.voiceFilePath;
    if (path != null) {
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (_) {
        // Best effort; the entry itself is already gone.
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Entry deleted')),
    );
  }

  void _openColoringBook(String theme) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ColoringBookScreen(initialTheme: theme),
      ),
    );
  }

  void _openAddCustomMoodDialog() {
    final nameCtrl = TextEditingController();
    Color picked = TuaColors.blush;
    const palette = [
      TuaColors.blush,
      TuaColors.lavender,
      TuaColors.sage,
      Color(0xFFFFDCC2),
      Color(0xFFFFF1B8),
      Color(0xFFB8D8EA),
      Color(0xFFF4B6C2),
      Color(0xFFC3B1E1),
      Color(0xFFA8D5BA),
      Color(0xFFFFC8A2),
      Color(0xFFE2D4F0),
      Color(0xFFD5E8D4),
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Add custom mood tile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Mood name'),
              ),
              const SizedBox(height: 12),
              const Text('Choose tile colour', style: TextStyle(fontSize: 12, color: TuaColors.muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: palette.map((c) {
                  return GestureDetector(
                    onTap: () => setDlg(() => picked = c),
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: c,
                      child: picked == c ? const Icon(Icons.check, size: 15) : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                ref.read(tuaStateProvider).addCustomMood(nameCtrl.text, picked);
                Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatShortDate(DateTime d) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return '${months[d.month - 1]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);
    final filtered = state.entries.where((e) {
      final matchesMood = _moodFilter == 'all' || e.mood.toLowerCase() == _moodFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          e.text.toLowerCase().contains(q) ||
          e.mood.toLowerCase().contains(q) ||
          e.tags.any((t) => t.toLowerCase().contains(q));
      return matchesMood && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Library', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            Text('${filtered.length} entries', style: const TextStyle(color: TuaColors.muted, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          'COZY COLOURING BOOKS',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openColoringBook('flower'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Text('🌸', style: TextStyle(fontSize: 22)),
                        SizedBox(height: 4),
                        Text('Flowers', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openColoringBook('dino'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Text('🦕', style: TextStyle(fontSize: 22)),
                        SizedBox(height: 4),
                        Text('Cute Dino', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openColoringBook('cloud'),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Text('☁️', style: TextStyle(fontSize: 22)),
                        SizedBox(height: 4),
                        Text('Cozy Cloud', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, size: 20),
            hintText: 'Search thoughts, moods, tags...',
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: const Text('all'),
                  selected: _moodFilter == 'all',
                  onSelected: (_) => setState(() => _moodFilter = 'all'),
                ),
              ),
              ...state.moods.map(
                (m) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(m.label.toLowerCase()),
                    selected: _moodFilter == m.label.toLowerCase(),
                    selectedColor: m.color,
                    onSelected: (_) => setState(() => _moodFilter = m.label.toLowerCase()),
                  ),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('custom mood'),
                onPressed: _openAddCustomMoodDialog,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        MasonryGridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final entry = filtered[index];
            final isPlaying = _playingEntryId == entry.id;
            return Card(
              color: entry.moodColor.withValues(alpha: 0.65),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_formatShortDate(entry.createdAt)} · ${entry.mood.toUpperCase()}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: TuaColors.ink),
                            ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            iconSize: 18,
                            tooltip: 'Delete entry',
                            color: TuaColors.ink,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _confirmDeleteEntry(entry),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(entry.text, style: const TextStyle(color: TuaColors.ink, height: 1.35)),
                    if (entry.isVoiceNote) ...[
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: entry.voiceFilePath != null ? () => _toggleVoicePlay(entry) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(isPlaying ? Icons.stop : Icons.play_arrow, size: 16, color: TuaColors.ink),
                              const SizedBox(width: 4),
                              Text(
                                isPlaying
                                    ? 'Playing...'
                                    : 'Voice ${entry.voiceDurationSeconds}s',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: TuaColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (entry.win.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        '✨ Win: ${entry.win}',
                        style: const TextStyle(fontSize: 11, color: TuaColors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ColorRegion {
  _ColorRegion(this.path);
  final Path path;
}

class ColoringBookScreen extends StatefulWidget {
  const ColoringBookScreen({super.key, required this.initialTheme});
  final String initialTheme;

  @override
  State<ColoringBookScreen> createState() => _ColoringBookScreenState();
}

class _ColoringBookScreenState extends State<ColoringBookScreen> {
  static const Map<String, List<String>> _pagesByBook = {
    'flower': ['Tulip Bouquet', 'Lotus Pond', 'Daisy Crown', 'Rose Garden', 'Sunflower'],
    'dino': ['Baby Dino', 'Dino & Egg', 'Dino in Rain', 'Sleepy Dino', 'Dino & Tulip'],
    'cloud': ['Cloud & Rainbow', 'Starry Cloud', 'Raindrop Cloud', 'Crescent Moon', 'Tea & Cloud'],
  };

  late String _book;
  int _page = 0;
  Color _selectedColor = TuaColors.blush;
  final Map<String, List<Color>> _savedPages = {};

  @override
  void initState() {
    super.initState();
    _book = _pagesByBook.containsKey(widget.initialTheme) ? widget.initialTheme : 'flower';
  }

  List<_ColorRegion> _buildRegions(String book, int page) {
    // All shapes drawn on a 300x300 logical canvas
    if (book == 'flower') {
      switch (page) {
        case 0: // Tulip Bouquet
          return [
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(105, 195, 90, 75), const Radius.circular(14)))), // Pot
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(112, 120, 8, 76))), // Left stem
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(146, 100, 8, 96))), // Mid stem
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(180, 120, 8, 76))), // Right stem
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(78, 145, 38, 22))), // Left leaf
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(184, 145, 38, 22))), // Right leaf
            _ColorRegion(_tulipCup(116, 118, 42)), // Left tulip
            _ColorRegion(_tulipCup(184, 118, 42)), // Right tulip
            _ColorRegion(_tulipCup(150, 98, 48)), // Center tulip
          ];
        case 1: // Lotus Pond
          return [
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(45, 200, 210, 48))), // Lily pad
            _ColorRegion(_petal(150, 165, -0.75, 42, 92)), // Outer left
            _ColorRegion(_petal(150, 165, 0.75, 42, 92)), // Outer right
            _ColorRegion(_petal(150, 168, -0.35, 42, 98)), // Inner left
            _ColorRegion(_petal(150, 168, 0.35, 42, 98)), // Inner right
            _ColorRegion(_petal(150, 170, 0, 46, 108)), // Center petal
          ];
        case 2: // Daisy Crown
          final regions = <_ColorRegion>[
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(145, 160, 10, 110))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(105, 215, 44, 22))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(152, 200, 44, 22))),
          ];
          for (int i = 0; i < 8; i++) {
            final a = (i * pi) / 4;
            regions.add(_ColorRegion(_petal(150 + cos(a) * 18, 120 + sin(a) * 18, a + pi / 2, 28, 64)));
          }
          regions.add(_ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 120), radius: 28))));
          return regions;
        case 3: // Rose Garden
          return [
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(145, 165, 10, 105))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(102, 205, 46, 22))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(152, 215, 46, 22))),
            _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 115), radius: 66))), // Outer petals
            _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 115), radius: 46))), // Mid petals
            _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 115), radius: 24))), // Rose bud
          ];
        default: // Sunflower
          final regions = <_ColorRegion>[
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(144, 165, 12, 110))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(98, 210, 48, 24))),
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(154, 195, 48, 24))),
          ];
          for (int i = 0; i < 10; i++) {
            final a = (i * 2 * pi) / 10;
            regions.add(_ColorRegion(_petal(150 + cos(a) * 28, 120 + sin(a) * 28, a + pi / 2, 24, 58)));
          }
          regions.add(_ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 120), radius: 38))));
          return regions;
      }
    }

    if (book == 'dino') {
      switch (page) {
        case 0: // Baby Dino
          return [
            _ColorRegion(_dinoTail()),
            _ColorRegion(_triangle(108, 130, 22)),
            _ColorRegion(_triangle(96, 155, 22)),
            _ColorRegion(_triangle(92, 182, 22)),
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(102, 135, 92, 85), const Radius.circular(42)))), // Body
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(134, 155, 50, 58))), // Belly
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(112, 68, 78, 68), const Radius.circular(32)))), // Head
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(114, 212, 24, 34), const Radius.circular(10)))), // Leg L
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(156, 212, 24, 34), const Radius.circular(10)))), // Leg R
          ];
        case 1: // Dino & Egg
          return [
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(60, 220, 180, 38))), // Nest
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(112, 74, 76, 66), const Radius.circular(32)))), // Baby dino head
            _ColorRegion(_crackedEggBottom()), // Egg bottom
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(110, 178, 22, 22))), // Spot 1
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(162, 195, 26, 20))), // Spot 2
          ];
        case 2: // Dino in Rain
          return [
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(75, 232, 150, 30))), // Puddle
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(110, 145, 76, 86), const Radius.circular(36)))), // Dino body
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(115, 96, 64, 54), const Radius.circular(26)))), // Dino head
            _ColorRegion(Path()..arcTo(const Rect.fromLTWH(72, 36, 156, 96), pi, pi, true)..close()), // Umbrella
            _ColorRegion(_drop(60, 130, 18)), // Raindrop 1
            _ColorRegion(_drop(235, 145, 18)), // Raindrop 2
          ];
        case 3: // Sleepy Dino
          return [
            _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(228, 72), radius: 24))), // Moon
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(56, 195, 188, 52), const Radius.circular(24)))), // Pillow
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(88, 132, 120, 74), const Radius.circular(36)))), // Curled dino
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(160, 112, 62, 54))), // Dino head
          ];
        default: // Dino & Tulip
          return [
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(85, 140, 88, 86), const Radius.circular(38)))), // Body
            _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(96, 78, 70, 62), const Radius.circular(28)))), // Head
            _ColorRegion(Path()..addRect(const Rect.fromLTWH(214, 150, 8, 82))), // Tulip stem
            _ColorRegion(Path()..addOval(const Rect.fromLTWH(180, 185, 36, 18))), // Leaf
            _ColorRegion(_tulipCup(218, 148, 42)), // Tulip
          ];
      }
    }

    // Cozy Cloud (5 pages)
    switch (page) {
      case 0: // Cloud & Rainbow
        return [
          _ColorRegion(Path()..arcTo(const Rect.fromLTWH(45, 70, 210, 180), pi, pi, true)..close()), // Rainbow outer
          _ColorRegion(Path()..arcTo(const Rect.fromLTWH(70, 95, 160, 155), pi, pi, true)..close()), // Rainbow mid
          _ColorRegion(Path()..arcTo(const Rect.fromLTWH(95, 120, 110, 130), pi, pi, true)..close()), // Rainbow inner
          _ColorRegion(_cloudPath(100, 175, 1.0)), // Left cloud
          _ColorRegion(_cloudPath(205, 175, 0.9)), // Right cloud
        ];
      case 1: // Starry Cloud
        return [
          _ColorRegion(_cloudPath(150, 115, 1.45)), // Big fluffy cloud
          _ColorRegion(_starPath(90, 205, 22)),
          _ColorRegion(_starPath(150, 225, 26)),
          _ColorRegion(_starPath(210, 205, 22)),
          _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(235, 65), radius: 22))),
        ];
      case 2: // Raindrop Cloud
        return [
          _ColorRegion(_cloudPath(150, 105, 1.5)),
          _ColorRegion(_drop(92, 195, 24)),
          _ColorRegion(_drop(150, 210, 26)),
          _ColorRegion(_drop(208, 195, 24)),
          _ColorRegion(Path()..addOval(const Rect.fromLTWH(75, 245, 150, 26))),
        ];
      case 3: // Crescent Moon
        return [
          _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 135), radius: 68))),
          _ColorRegion(_cloudPath(180, 185, 1.15)),
          _ColorRegion(_starPath(78, 92, 20)),
          _ColorRegion(_starPath(226, 84, 18)),
        ];
      default: // Tea & Cloud
        return [
          _ColorRegion(Path()..addOval(const Rect.fromLTWH(70, 225, 160, 28))), // Saucer
          _ColorRegion(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(95, 150, 110, 76), const Radius.circular(28)))), // Cup
          _ColorRegion(Path()..addOval(Rect.fromCircle(center: const Offset(150, 188), radius: 18))), // Heart/circle badge
          _ColorRegion(_cloudPath(150, 92, 1.1)), // Steam cloud
        ];
    }
  }

  static Path _tulipCup(double cx, double cy, double s) {
    return Path()
      ..moveTo(cx - s * 0.55, cy - s * 0.5)
      ..lineTo(cx - s * 0.25, cy - s * 0.2)
      ..lineTo(cx, cy - s * 0.65)
      ..lineTo(cx + s * 0.25, cy - s * 0.2)
      ..lineTo(cx + s * 0.55, cy - s * 0.5)
      ..quadraticBezierTo(cx + s * 0.65, cy + s * 0.35, cx, cy + s * 0.35)
      ..quadraticBezierTo(cx - s * 0.65, cy + s * 0.35, cx - s * 0.55, cy - s * 0.5)
      ..close();
  }

  static Path _petal(double cx, double cy, double angle, double w, double h) {
    final p = Path()..addOval(Rect.fromCenter(center: Offset(0, -h * 0.45), width: w, height: h));
    final m = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..rotateZ(angle);
    return p.transform(m.storage);
  }

  static Path _triangle(double x, double y, double size) {
    return Path()
      ..moveTo(x, y)
      ..lineTo(x - size, y + size * 0.5)
      ..lineTo(x, y + size)
      ..close();
  }

  static Path _dinoTail() {
    return Path()
      ..moveTo(106, 185)
      ..quadraticBezierTo(52, 195, 58, 165)
      ..quadraticBezierTo(72, 215, 112, 212)
      ..close();
  }

  static Path _crackedEggBottom() {
    return Path()
      ..moveTo(88, 148)
      ..lineTo(112, 134)
      ..lineTo(132, 150)
      ..lineTo(152, 134)
      ..lineTo(174, 150)
      ..lineTo(212, 148)
      ..quadraticBezierTo(212, 232, 150, 232)
      ..quadraticBezierTo(88, 232, 88, 148)
      ..close();
  }

  static Path _drop(double cx, double cy, double r) {
    return Path()
      ..moveTo(cx, cy - r * 1.4)
      ..quadraticBezierTo(cx + r, cy, cx, cy + r)
      ..quadraticBezierTo(cx - r, cy, cx, cy - r * 1.4)
      ..close();
  }

  static Path _cloudPath(double cx, double cy, double scale) {
    final p1 = Path()..addOval(Rect.fromCircle(center: Offset(cx - 28 * scale, cy + 4 * scale), radius: 24 * scale));
    final p2 = Path()..addOval(Rect.fromCircle(center: Offset(cx, cy - 10 * scale), radius: 30 * scale));
    final p3 = Path()..addOval(Rect.fromCircle(center: Offset(cx + 28 * scale, cy + 4 * scale), radius: 24 * scale));
    final base = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 46 * scale, cy - 2 * scale, 92 * scale, 30 * scale), Radius.circular(14 * scale)));
    return Path.combine(PathOperation.union, Path.combine(PathOperation.union, p1, p2), Path.combine(PathOperation.union, p3, base));
  }

  static Path _starPath(double cx, double cy, double r) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -pi / 2 + (i * pi / 5);
      final pt = Offset(cx + cos(a) * rad, cy + sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    return path;
  }

  List<Color> _colorsFor(String book, int page, int count) {
    final key = '${book}_$page';
    final list = _savedPages.putIfAbsent(key, () => List<Color>.filled(count, Colors.white));
    if (list.length != count) {
      _savedPages[key] = List<Color>.filled(count, Colors.white);
      return _savedPages[key]!;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pagesByBook[_book]!;
    final regions = _buildRegions(_book, _page);
    final colors = _colorsFor(_book, _page, regions.length);

    final palette = [
      TuaColors.blush,
      TuaColors.lavender,
      TuaColors.sage,
      const Color(0xFFFFDCC2),
      const Color(0xFFFFF1B8),
      const Color(0xFFB8D8EA),
      const Color(0xFFF4B6C2),
      Colors.white,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${pages[_page]} (${_page + 1}/${pages.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Tap any part of the drawing to fill it', style: TextStyle(color: TuaColors.muted)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: palette.map((c) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = c),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: c,
                    child: _selectedColor == c ? const Icon(Icons.check, size: 16) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.black12),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = constraints.biggest.shortestSide;
                        final scale = size / 300.0;
                        return GestureDetector(
                          onTapDown: (details) {
                            final pt = Offset(details.localPosition.dx / scale, details.localPosition.dy / scale);
                            for (int i = regions.length - 1; i >= 0; i--) {
                              if (regions[i].path.contains(pt)) {
                                setState(() => colors[i] = _selectedColor);
                                break;
                              }
                            }
                          },
                          child: CustomPaint(
                            size: Size(size, size),
                            painter: _VectorColoringPainter(
                              regions: regions,
                              colors: colors,
                              book: _book,
                              page: _page,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() => _page = (_page + pages.length - 1) % pages.length),
                  child: const Text('◀ Prev Page'),
                ),
                TextButton(
                  onPressed: () => setState(() => colors.fillRange(0, colors.length, Colors.white)),
                  child: const Text('Clear'),
                ),
                TextButton(
                  onPressed: () => setState(() => _page = (_page + 1) % pages.length),
                  child: const Text('Next Page ▶'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VectorColoringPainter extends CustomPainter {
  _VectorColoringPainter({
    required this.regions,
    required this.colors,
    required this.book,
    required this.page,
  });

  final List<_ColorRegion> regions;
  final List<Color> colors;
  final String book;
  final int page;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 300.0;
    canvas.save();
    canvas.scale(scale, scale);

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = TuaColors.ink
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < regions.length; i++) {
      fillPaint.color = colors[i];
      canvas.drawPath(regions[i].path, fillPaint);
      canvas.drawPath(regions[i].path, strokePaint);
    }

    // Cute face details on dinos/clouds so they look alive
    final detailPaint = Paint()..color = TuaColors.ink;
    if (book == 'dino') {
      final eyePos = page == 3 ? const Offset(196, 134) : const Offset(164, 96);
      canvas.drawCircle(eyePos, 4, detailPaint);
    } else if (book == 'cloud' && (page == 1 || page == 2 || page == 4)) {
      canvas.drawCircle(const Offset(136, 108), 3.5, detailPaint);
      canvas.drawCircle(const Offset(164, 108), 3.5, detailPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VectorColoringPainter oldDelegate) => true;
}
