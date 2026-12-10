import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../core/crisis_detector.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onGoToTab,
  });

  final void Function(int index) onGoToTab;

  String _formattedDate() {
    const weekdays = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY'
    ];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC'
    ];
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tuaStateProvider);
    final dayInCycle = state.periodStarts.isEmpty
        ? 18
        : DateTime.now().difference(state.periodStarts.last).inDays + 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formattedDate(),
                  style: const TextStyle(
                    color: TuaColors.muted,
                    fontSize: 11,
                    letterSpacing: 0.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hey, welcome back',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            Material(
              color: Theme.of(context).colorScheme.surface,
              shape: const CircleBorder(),
              elevation: 1,
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, size: 20),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF1B8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '🌸 ${state.streakDays}-day streak · grace day ready',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: TuaColors.ink),
            ),
          ),
        ),
        if (state.cycleEnabled) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () => onGoToTab(3),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: TuaColors.blush,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '🌷 Day $dayInCycle · Luteal',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: TuaColors.ink),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Card(
              elevation: 1,
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "today's gentle check-in",
                      style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                          color: TuaColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'How does your mind feel right now?',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '60 seconds · text or voice · 100% on your phone',
                      style: TextStyle(color: TuaColors.muted),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28)),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CheckInScreen(),
                            ),
                          );
                        },
                        child: const Text('Check in with Tua'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: -8,
              child: Container(
                width: 78,
                height: 18,
                decoration: BoxDecoration(
                  color: TuaColors.blush.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          color: TuaColors.lavender.withValues(alpha: 0.85),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'GENTLE PROMPT',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: TuaColors.ink),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '"What is one small thing that felt soft or kind today?"',
                  style: TextStyle(fontSize: 15, color: TuaColors.ink),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Card(
                color: TuaColors.blush.withValues(alpha: 0.85),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onGoToTab(1),
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🫧', style: TextStyle(fontSize: 22)),
                        SizedBox(height: 8),
                        Text('Talk to Tua',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: TuaColors.ink)),
                        SizedBox(height: 2),
                        Text('warm, non-judgmental',
                            style: TextStyle(
                                color: TuaColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                color: TuaColors.sage.withValues(alpha: 0.85),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const InsightsScreen(),
                      ),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('✨', style: TextStyle(fontSize: 22)),
                        SizedBox(height: 8),
                        Text('Weekly Card',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: TuaColors.ink)),
                        SizedBox(height: 2),
                        Text('patterns & wrapped',
                            style: TextStyle(
                                color: TuaColors.muted, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  int _selectedMoodIdx = 0;
  final Set<String> _selectedTags = {'rest'};
  final _textCtrl = TextEditingController();
  final _winCtrl = TextEditingController();
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  String? _recordedPath;
  String? _buddyReply;
  bool _crisisTriggered = false;

  Future<void> _toggleVoiceRecording() async {
    if (_isRecording) {
      _recordTimer?.cancel();
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _recordedPath = path ?? _recordedPath;
      });
      return;
    }

    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Microphone permission is needed to record a voice note.')),
      );
      if (status.isPermanentlyDenied) {
        openAppSettings();
      }
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    final outPath = p.join(
        dir.path, 'tua_voice_${DateTime.now().millisecondsSinceEpoch}.m4a');
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc),
        path: outPath);
    if (!mounted) return;
    setState(() {
      _isRecording = true;
      _recordSeconds = 0;
      _recordedPath = outPath;
    });
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  void _addCustomMood() {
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
          title: const Text('Add custom mood'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Mood name (e.g. cozy, hopeful)'),
              ),
              const SizedBox(height: 14),
              const Text('Choose tile colour',
                  style: TextStyle(fontSize: 12, color: TuaColors.muted)),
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
                      child: picked == c
                          ? const Icon(Icons.check, size: 15)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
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

  void _addCustomTag() {
    final tagCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add context tag'),
        content: TextField(
          controller: tagCtrl,
          decoration:
              const InputDecoration(labelText: 'Tag (e.g. music, study)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              ref.read(tuaStateProvider).addCustomTag(tagCtrl.text);
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_isRecording) {
      _recordTimer?.cancel();
      final path = await _recorder.stop();
      _isRecording = false;
      _recordedPath = path ?? _recordedPath;
    }

    final state = ref.read(tuaStateProvider);
    final mood = state.moods[_selectedMoodIdx];
    final text = _textCtrl.text.trim();
    final crisis = CrisisDetector.inspect('$text ${_winCtrl.text}');
    final hasVoice = _recordedPath != null;

    state.addEntry(
      JournalEntryModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        mood: mood.label,
        moodColor: mood.color,
        text: text.isEmpty
            ? (hasVoice
                ? 'Private voice note (${_recordSeconds}s)'
                : 'Checked in softly (${mood.label}).')
            : text,
        tags: _selectedTags.toList(),
        win: _winCtrl.text.trim(),
        createdAt: DateTime.now(),
        isVoiceNote: hasVoice,
        voiceFilePath: _recordedPath,
        voiceDurationSeconds: _recordSeconds,
      ),
    );

    if (!mounted) return;

    if (crisis.triggered) {
      setState(() {
        _crisisTriggered = true;
        _buddyReply =
            'It sounds like things feel really heavy right now. You are not alone.\n'
            '• Emergency (India): 112\n'
            '• Tele-MANAS (24/7 free): 14416 or 1800-891-4416\n'
            '• KIRAN Helpline: 1800-599-0019';
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved privately on your phone 💜')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _recorder.dispose();
    _textCtrl.dispose();
    _winCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('60-sec check-in')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('1. Tap a mood blob',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...List.generate(state.moods.length, (i) {
                final m = state.moods[i];
                return ChoiceChip(
                  avatar: Text(m.emoji),
                  label: Text(m.label),
                  selected: _selectedMoodIdx == i,
                  selectedColor: m.color,
                  onSelected: (_) => setState(() => _selectedMoodIdx = i),
                );
              }),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Add mood'),
                onPressed: _addCustomMood,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('2. Say it softly (optional)',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _textCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: "Write whatever's on your mind...",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: Icon(
                _isRecording
                    ? Icons.stop_circle
                    : (_recordedPath != null ? Icons.check_circle : Icons.mic),
                size: 18,
                color: _isRecording ? Colors.red : null,
              ),
              label: Text(
                _isRecording
                    ? 'Recording ${_recordSeconds}s — Tap to stop'
                    : (_recordedPath != null
                        ? 'Voice note recorded (${_recordSeconds}s) · Tap to re-record'
                        : 'Record voice note (on-device)'),
              ),
              onPressed: _toggleVoiceRecording,
            ),
          ),
          const SizedBox(height: 16),
          const Text('3. Context tags',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...state.tags.map((t) {
                final sel = _selectedTags.contains(t);
                return FilterChip(
                  label: Text('#$t'),
                  selected: sel,
                  onSelected: (v) {
                    setState(() {
                      if (v) {
                        _selectedTags.add(t);
                      } else {
                        _selectedTags.remove(t);
                      }
                    });
                  },
                );
              }),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('Add tag'),
                onPressed: _addCustomTag,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('4. One-line win',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _winCtrl,
            decoration: const InputDecoration(
              hintText: 'e.g., drank water, stepped outside...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submit,
            child: const Text('Save & hear from Tua'),
          ),
          if (_buddyReply != null) ...[
            const SizedBox(height: 14),
            Card(
              color: _crisisTriggered
                  ? Colors.red.shade50
                  : TuaColors.sage.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_buddyReply!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
