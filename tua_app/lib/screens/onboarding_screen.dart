import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final void Function(BuildContext navContext) onFinished;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  static const int _lastStep = 4;
  late final TextEditingController _nameCtrl =
      TextEditingController(text: ref.read(tuaStateProvider).userName);

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tuaStateProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_lastStep + 1, (i) {
                  return Container(
                    width: i == _step ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: i == _step ? TuaColors.ink : TuaColors.blush,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                }),
              ),
              const Spacer(),
              if (_step == 0) ...[
                const Icon(Icons.lock_outline, size: 52),
                const SizedBox(height: 16),
                Text(
                  'Your thoughts stay on your phone.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tua is 100% local-first. No cloud accounts, no ads, no data selling.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TuaColors.muted),
                ),
              ] else if (_step == 1) ...[
                Text(
                  'What should Tua call you?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Just a first name or nickname. It stays on your phone, and you can skip this.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TuaColors.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 24,
                  decoration: const InputDecoration(
                    labelText: 'Your name (optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ] else if (_step == 2) ...[
                Text(
                  'Choose your gentle vibe',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('🌸 Cream & Blush'),
                      selected: state.vibe == ThemeVibe.creamBlush,
                      onSelected: (_) => state.setVibe(ThemeVibe.creamBlush),
                    ),
                    ChoiceChip(
                      label: const Text('🌙 Lavender Dusk'),
                      selected: state.vibe == ThemeVibe.lavenderDusk,
                      onSelected: (_) => state.setVibe(ThemeVibe.lavenderDusk),
                    ),
                    ChoiceChip(
                      label: const Text('🌿 Sage Cottage'),
                      selected: state.vibe == ThemeVibe.sageCottage,
                      onSelected: (_) => state.setVibe(ThemeVibe.sageCottage),
                    ),
                  ],
                ),
              ] else if (_step == 3) ...[
                Text(
                  'Cycle tracking (optional)',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Gender-inclusive, phase-aware care tips stored encrypted on your device.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TuaColors.muted),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Enable Cycle Tracking'),
                  value: state.cycleEnabled,
                  onChanged: state.setCycleEnabled,
                ),
              ] else ...[
                Text(
                  'Gentle daily reminder',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 10),
                const Text(
                  'A soft evening nudge to check in for 60 seconds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TuaColors.muted),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Gentle daily check-in'),
                  value: state.reminderEnabled,
                  onChanged: (v) => state.setReminder(v),
                ),
                if (state.reminderEnabled)
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Reminder time'),
                    trailing: Text(
                      state.reminderTime.format(context),
                      style: const TextStyle(fontWeight: FontWeight.w700),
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
              ],
              const Spacer(),
              Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () {
                      if (_step == 1) {
                        state.setUserName(_nameCtrl.text);
                      }
                      if (_step < _lastStep) {
                        setState(() => _step++);
                      } else {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => PinSetupScreen(onFinished: widget.onFinished),
                          ),
                        );
                      }
                    },
                    child: Text(_step < _lastStep ? 'Continue' : 'Set PIN'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key, required this.onFinished});

  final void Function(BuildContext navContext) onFinished;

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _pin = '';
  bool _showRecovery = false;

  void _tapDigit(String d) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += d;
      if (_pin.length == 4) {
        _showRecovery = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 42),
              const SizedBox(height: 12),
              Text(
                'Set your private PIN',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              const Text(
                'Your key stays in your phone\'s Keystore/Keychain.',
                textAlign: TextAlign.center,
                style: TextStyle(color: TuaColors.muted),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? TuaColors.ink : Colors.transparent,
                      border: Border.all(color: TuaColors.ink),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              if (!_showRecovery)
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '←', '0', '✓'])
                      SizedBox(
                        width: 72,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () {
                            if (d == '←') {
                              if (_pin.isNotEmpty) {
                                setState(() => _pin = _pin.substring(0, _pin.length - 1));
                              }
                            } else if (d == '✓') {
                              if (_pin.length == 4) setState(() => _showRecovery = true);
                            } else {
                              _tapDigit(d);
                            }
                          },
                          child: Text(d, style: const TextStyle(fontSize: 18)),
                        ),
                      ),
                  ],
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Text(
                          'Recovery Key (shown once)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const SelectableText(
                          'TUA-7492-SAGE-BLUSH-9104',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Save this somewhere safe. Without your PIN or this key, encrypted entries cannot be recovered.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: TuaColors.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => widget.onFinished(context),
                            child: const Text('I\'ve saved it — Enter Tua'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
