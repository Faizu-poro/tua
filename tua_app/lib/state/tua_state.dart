import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../theme/tua_theme.dart';

enum ThemeVibe { creamBlush, lavenderDusk, sageCottage }

class MoodOption {
  MoodOption({required this.label, required this.emoji, required this.color});
  final String label;
  final String emoji;
  final Color color;
}

class JournalEntryModel {
  JournalEntryModel({
    required this.id,
    required this.mood,
    required this.moodColor,
    required this.text,
    required this.tags,
    required this.win,
    required this.createdAt,
    this.isVoiceNote = false,
    this.voiceFilePath,
    this.voiceDurationSeconds = 0,
  });

  final String id;
  final String mood;
  final Color moodColor;
  final String text;
  final List<String> tags;
  final String win;
  final DateTime createdAt;
  final bool isVoiceNote;
  final String? voiceFilePath;
  final int voiceDurationSeconds;
}

class AvatarConfig {
  Color skin = const Color(0xFFF2C6A0);
  Color hair = const Color(0xFF4A3548);
  String hairStyle = 'bob'; // bob | long | bun
  String style = 'tshirt_pants'; // tshirt_pants | dress
  Color topColor = const Color(0xFFD9CCF0);
  Color pantsColor = const Color(0xFF5C5263);
  bool cap = false;
  Color capColor = const Color(0xFFF7D6DC);
}

class TuaAppState extends ChangeNotifier {
  TuaAppState() {
    _loadUserName();
    _loadCycleData();
  }

  static const String _nameKey = 'tua_user_name_v1';
  static const FlutterSecureStorage _secure = FlutterSecureStorage();

  /// What Tua should call the user. Empty means "no name given".
  String userName = '';

  /// Keeps only letters, spaces, apostrophes, hyphens and dots, and limits the
  /// length. The name is also sent to the on-device AI as part of its
  /// instructions, so nothing else (line breaks, symbols) is allowed through.
  static String cleanName(String raw) {
    var name = raw
        .replaceAll(RegExp(r"[^\p{L}\p{M} '\-\.]", unicode: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (name.length > 24) name = name.substring(0, 24).trim();
    return name;
  }

  Future<void> _loadUserName() async {
    try {
      final saved = await _secure.read(key: _nameKey);
      if (saved != null && saved.isNotEmpty) {
        userName = cleanName(saved);
        notifyListeners();
      }
    } catch (_) {
      // Name just stays empty if secure storage is unavailable.
    }
  }

  Future<void> setUserName(String raw) async {
    userName = cleanName(raw);
    notifyListeners();
    try {
      if (userName.isEmpty) {
        await _secure.delete(key: _nameKey);
      } else {
        await _secure.write(key: _nameKey, value: userName);
      }
    } catch (_) {
      // Keep the in-memory name even if saving fails.
    }
  }

  ThemeVibe vibe = ThemeVibe.creamBlush;
  bool darkMode = false;
  bool cycleEnabled = true;
  bool discreetMode = false;
  bool reminderEnabled = true;
  TimeOfDay reminderTime = const TimeOfDay(hour: 20, minute: 30);
  int streakDays = 4;

  /// First day of each logged period, oldest first (date only, no time).
  /// Stored encrypted on this device only.
  final List<DateTime> periodStarts = [];

  /// Typical number of bleeding days, used to draw periods on the calendar.
  int periodLength = 5;

  static const String _cycleKey = 'tua_cycle_data_v1';

  final AvatarConfig avatar = AvatarConfig();
  Color journalCoverColor = const Color(0xFFF7D6DC);
  String journalRibbon = 'bow';

  final List<MoodOption> moods = [
    MoodOption(label: 'Soft', emoji: '🌸', color: TuaColors.blush),
    MoodOption(label: 'Calm', emoji: '🌿', color: TuaColors.sage),
    MoodOption(label: 'Tired', emoji: '🌙', color: TuaColors.lavender),
    MoodOption(label: 'Anxious', emoji: '🫧', color: const Color(0xFFB8D8EA)),
    MoodOption(label: 'Grateful', emoji: '✨', color: const Color(0xFFFFF1B8)),
  ];

  final List<String> tags = [
    'rest',
    'work',
    'period',
    'friends',
    'walk',
    'tea',
  ];

  final List<JournalEntryModel> entries = [
    JournalEntryModel(
      id: '1',
      mood: 'Soft',
      moodColor: TuaColors.blush,
      text: 'Morning breath — taking things one slow step at a time today.',
      tags: ['rest', 'tea'],
      win: 'Drank warm water before checking my phone.',
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    JournalEntryModel(
      id: '2',
      mood: 'Calm',
      moodColor: TuaColors.sage,
      text: 'Walked outside for ten minutes and noticed the breeze in the trees.',
      tags: ['walk'],
      win: 'Stepped outside without headphones.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    JournalEntryModel(
      id: '3',
      mood: 'Tired',
      moodColor: TuaColors.lavender,
      text: 'Luteal energy dip today. Letting myself have a softer evening.',
      tags: ['rest', 'period'],
      win: 'Said no to an extra call.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  Color get accentColor {
    switch (vibe) {
      case ThemeVibe.creamBlush:
        return TuaColors.blush;
      case ThemeVibe.lavenderDusk:
        return TuaColors.lavender;
      case ThemeVibe.sageCottage:
        return TuaColors.sage;
    }
  }

  void setVibe(ThemeVibe v) {
    vibe = v;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
  }

  void setCycleEnabled(bool value) {
    cycleEnabled = value;
    notifyListeners();
  }

  void setDiscreetMode(bool value) {
    discreetMode = value;
    notifyListeners();
  }

  void setReminder(bool enabled, [TimeOfDay? time]) {
    reminderEnabled = enabled;
    if (time != null) reminderTime = time;
    notifyListeners();
  }

  void addCustomMood(String label, Color color) {
    if (label.trim().isEmpty) return;
    moods.add(MoodOption(label: label.trim(), emoji: '🌷', color: color));
    notifyListeners();
  }

  void addCustomTag(String tag) {
    final clean = tag.trim().toLowerCase();
    if (clean.isEmpty || tags.contains(clean)) return;
    tags.add(clean);
    notifyListeners();
  }

  void addEntry(JournalEntryModel entry) {
    entries.insert(0, entry);
    streakDays++;
    notifyListeners();
  }

  /// Permanently removes a journal entry. Returns the removed entry, or null
  /// if no entry with that id exists.
  JournalEntryModel? deleteEntry(String id) {
    final index = entries.indexWhere((e) => e.id == id);
    if (index == -1) return null;
    final removed = entries.removeAt(index);
    notifyListeners();
    return removed;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Future<void> _loadCycleData() async {
    try {
      final raw = await _secure.read(key: _cycleKey);
      if (raw == null || raw.isEmpty) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final starts = (data['starts'] as List<dynamic>? ?? [])
          .map((e) => DateTime.tryParse(e as String))
          .whereType<DateTime>()
          .map(_dateOnly)
          .toSet()
          .toList()
        ..sort();
      periodStarts
        ..clear()
        ..addAll(starts);
      final len = data['periodLength'];
      if (len is int && len >= 2 && len <= 10) periodLength = len;
      notifyListeners();
    } catch (_) {
      // Start with no cycle data if it can't be read.
    }
  }

  Future<void> _saveCycleData() async {
    try {
      if (periodStarts.isEmpty && periodLength == 5) {
        await _secure.delete(key: _cycleKey);
        return;
      }
      String iso(DateTime d) =>
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      await _secure.write(
        key: _cycleKey,
        value: jsonEncode({
          'starts': periodStarts.map(iso).toList(),
          'periodLength': periodLength,
        }),
      );
    } catch (_) {
      // Keep the in-memory data even if saving fails.
    }
  }

  /// Logs the first day of a period. If another period start is within 9 days
  /// (so it is almost certainly the same period), that date is corrected
  /// instead of adding a duplicate. Returns true if an existing date was
  /// corrected.
  bool logPeriodStart(DateTime date) {
    final d = _dateOnly(date);
    var corrected = false;
    final nearby = periodStarts.indexWhere((s) => s.difference(d).inDays.abs() < 10);
    if (nearby != -1) {
      periodStarts[nearby] = d;
      corrected = true;
    } else {
      periodStarts.add(d);
    }
    periodStarts.sort();
    notifyListeners();
    _saveCycleData();
    return corrected;
  }

  void removePeriodStart(DateTime date) {
    final d = _dateOnly(date);
    periodStarts.removeWhere((s) => s == d);
    notifyListeners();
    _saveCycleData();
  }

  void setPeriodLength(int days) {
    periodLength = days.clamp(2, 10);
    notifyListeners();
    _saveCycleData();
  }

  void wipeAllData() {
    entries.clear();
    streakDays = 0;
    periodStarts.clear();
    periodLength = 5;
    userName = '';
    _saveCycleData();
    _secure.delete(key: _nameKey).catchError((_) {});
    notifyListeners();
  }

  void notify() => notifyListeners();
}

final tuaStateProvider = ChangeNotifierProvider<TuaAppState>((ref) => TuaAppState());
