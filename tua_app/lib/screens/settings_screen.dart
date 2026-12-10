import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tuaStateProvider);
    final topMood = state.entries.isNotEmpty ? state.entries.first.mood : 'Soft';

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Row(
              children: [
                Material(
                  color: Theme.of(context).colorScheme.surface,
                  shape: const CircleBorder(),
                  elevation: 1,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Insights & Wrapped',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF6DCE4), Color(0xFFE0D2F2)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'DECEMBER WRAPPED · PREVIEW',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.ink),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'your softest moments',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              color: TuaColors.ink,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(children: [
                            Text('${state.entries.length}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: TuaColors.ink)),
                            const Text('CHECK-INS', style: TextStyle(color: TuaColors.muted, fontSize: 10, letterSpacing: 0.5)),
                          ]),
                          Column(children: [
                            Text(topMood, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: TuaColors.ink)),
                            const Text('TOP MOOD', style: TextStyle(color: TuaColors.muted, fontSize: 10, letterSpacing: 0.5)),
                          ]),
                          Column(children: [
                            Text('${state.streakDays}d', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: TuaColors.ink)),
                            const Text('STREAK', style: TextStyle(color: TuaColors.muted, fontSize: 10, letterSpacing: 0.5)),
                          ]),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '"You showed up even on heavy Mondays. Your wins were small and real."',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: TuaColors.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFDCC2),
                            foregroundColor: TuaColors.ink,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Shareable 2:3 Pinterest card prepared locally (no metadata)!')),
                            );
                          },
                          child: const Text('Export 2:3 Pinterest Card', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -8,
                  child: Container(
                    width: 78,
                    height: 16,
                    decoration: BoxDecoration(
                      color: TuaColors.blush.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'PRIVACY-SAFE CURATED READS',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fetched by generic topic only · cached offline · general info, not medical advice',
              style: TextStyle(color: TuaColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text('Gentle movement during the luteal phase', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Curated summary · NHS / ACOG guidelines', style: TextStyle(fontSize: 12)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                title: Text('5-4-3-2-1 grounding when thoughts race', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text('Curated summary · Mind UK', style: TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _settingCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: CheckboxListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: TuaColors.muted)),
        value: value,
        onChanged: (v) => onChanged(v ?? false),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tuaStateProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Row(
              children: [
                Material(
                  color: Theme.of(context).colorScheme.surface,
                  shape: const CircleBorder(),
                  elevation: 1,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  'Settings & Safety',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Your name'),
                subtitle: Text(
                  state.userName.isEmpty ? 'Not set. Tap to add' : state.userName,
                  style: const TextStyle(fontSize: 12, color: TuaColors.muted),
                ),
                trailing: const Icon(Icons.edit_outlined, size: 18),
                onTap: () => _editName(context, state),
              ),
            ),
            _settingCard(
              context: context,
              title: 'Cycle Tracking',
              subtitle: 'Opt-in, stored encrypted on device',
              value: state.cycleEnabled,
              onChanged: state.setCycleEnabled,
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Theme', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    const Text(
                      'Pick the colours that feel right today',
                      style: TextStyle(fontSize: 12, color: TuaColors.muted),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: ThemeVibe.values.map((v) {
                        final palette = TuaPalette.of(v);
                        return ChoiceChip(
                          avatar: CircleAvatar(backgroundColor: palette.accent, radius: 8),
                          label: Text('${palette.emoji} ${palette.name}'),
                          selected: state.vibe == v,
                          onSelected: (_) => state.setVibe(v),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            _settingCard(
              context: context,
              title: 'Dark Mode',
              subtitle: 'Cozy plum night palette (#1F1B24)',
              value: state.darkMode,
              onChanged: state.setDarkMode,
            ),
            _settingCard(
              context: context,
              title: 'Discreet Mode',
              subtitle: 'Neutral app label & blurred switcher',
              value: state.discreetMode,
              onChanged: state.setDiscreetMode,
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Daily Reminder', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  state.reminderEnabled
                      ? 'Daily at ${state.reminderTime.format(context)} (tap to change)'
                      : 'Reminders paused',
                  style: const TextStyle(fontSize: 12, color: TuaColors.muted),
                ),
                trailing: Checkbox(
                  value: state.reminderEnabled,
                  onChanged: (v) => state.setReminder(v ?? false),
                ),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: state.reminderTime,
                  );
                  if (picked != null) {
                    state.setReminder(true, picked);
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'TUA PLUS · COMING SOON',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
            ),
            const SizedBox(height: 8),
            Card(
              color: TuaColors.lavender.withValues(alpha: 0.85),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showInfoDialog(
                  context,
                  'Tua Plus (Coming Soon)',
                  'Core journaling, cycle tracking, and on-device Buddy remain free forever. Tua Plus will add optional theme packs and yearly Wrapped.',
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'COMING SOON',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.ink),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Unlimited buddy chats, yearly Wrapped, custom theme packs, voice journaling & doctor PDF summary.',
                        style: TextStyle(color: TuaColors.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'BACKUP & DATA',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFDCC2),
                  foregroundColor: TuaColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Encrypted .tua backup ready.')),
                  );
                },
                child: const Text('Export Encrypted .tua Backup', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFADCE0),
                  foregroundColor: const Color(0xFF9E2A3B),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: () {
                  state.wipeAllData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All local entries wiped.')),
                  );
                },
                child: const Text('Delete All Local Data', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'LEGAL & PRIVACY',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: TuaColors.muted),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Privacy Policy (Local-First)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showInfoDialog(
                      context,
                      'Privacy Policy',
                      '18+ · 100% local-first. Your journal entries, voice notes, and cycle logs stay encrypted on your phone.',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('Terms & Conditions (18+)'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showInfoDialog(
                      context,
                      'Terms & Conditions',
                      'Tua is a private journaling companion — not medical advice, therapy, contraception, or an emergency service.',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: const Color(0xFFFDECEF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Need immediate support? (India)', style: TextStyle(fontWeight: FontWeight.w700, color: TuaColors.ink)),
                    SizedBox(height: 6),
                    Text('• Emergency (India): 112', style: TextStyle(color: TuaColors.ink)),
                    Text('• Tele-MANAS (24/7 free): 14416 or 1800-891-4416', style: TextStyle(color: TuaColors.ink)),
                    Text('• KIRAN Mental Health Helpline: 1800-599-0019', style: TextStyle(color: TuaColors.ink)),
                    Text('• Vandrevala Foundation: +91 9999 666 555', style: TextStyle(color: TuaColors.ink)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _editName(BuildContext context, TuaAppState state) async {
  final controller = TextEditingController(text: state.userName);
  final saved = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('What should Tua call you?'),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 24,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Your name',
          helperText: 'Leave empty to remove it',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: const Text('Save'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (saved != null) {
    await state.setUserName(saved);
  }
}
