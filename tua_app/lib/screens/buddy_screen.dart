import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/buddy_engine.dart';
import '../core/crisis_detector.dart';
import '../core/on_device_runner.dart';
import '../state/tua_state.dart';
import '../theme/tua_theme.dart';

class _ChatMessage {
  _ChatMessage({required this.text, required this.isUser, this.isCrisis = false});
  String text;
  final bool isUser;
  final bool isCrisis;
}

class BuddyScreen extends ConsumerStatefulWidget {
  const BuddyScreen({super.key});

  @override
  ConsumerState<BuddyScreen> createState() => _BuddyScreenState();
}

class _BuddyScreenState extends ConsumerState<BuddyScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();

  final OnDeviceRunner _runner = OnDeviceRunner.instance;
  late final BuddyEngine _engine = BuddyEngine(_runner);

  final List<_ChatMessage> _messages = [];
  String _nameInChat = '';

  bool _checkingModel = true;
  bool _modelReady = false;
  bool _downloading = false;
  double _downloadProgress = 0.0;
  String? _downloadError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _nameInChat = ref.read(tuaStateProvider).userName;
    final hello = _nameInChat.isEmpty ? 'Hey.' : 'Hey, $_nameInChat.';
    _messages.add(
      _ChatMessage(
        text: '$hello I am Tua Buddy — everything we talk about stays on your phone. How are you feeling today?',
        isUser: false,
      ),
    );
    _checkModel();
  }

  Future<void> _checkModel() async {
    final ready = await _runner.isModelReady();
    if (!mounted) return;
    setState(() {
      _modelReady = ready;
      _checkingModel = false;
    });
  }

  String _friendlyError(Object e) {
    final msg = e.toString();
    final lower = msg.toLowerCase();
    if (lower.contains('space') || lower.contains('storage') || lower.contains('enospc')) {
      return 'Not enough free storage. The model needs about 2 GB free.';
    }
    if (lower.contains('socket') || lower.contains('network') || lower.contains('host lookup')) {
      return 'No internet connection. Connect to Wi-Fi and try again.';
    }
    return 'Download failed: $msg';
  }

  Future<void> _startModelDownload() async {
    if (_downloading || _modelReady) return;

    setState(() {
      _downloading = true;
      _downloadProgress = 0.0;
      _downloadError = null;
    });

    try {
      await for (final p in _runner.ensureModelDownloaded()) {
        if (!mounted) return;
        setState(() => _downloadProgress = p);
      }
      final ready = await _runner.isModelReady();
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _modelReady = ready;
        if (!ready) {
          _downloadError = 'The download finished but the model could not be found. Please try again.';
        } else {
          _messages.add(
            _ChatMessage(
              text: 'I am ready. Everything from here stays on your phone — what is on your mind?',
              isUser: false,
            ),
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _downloadError = _friendlyError(e);
      });
    }
  }

  void _showLimitsModal() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About Tua Buddy'),
        content: const Text(
          'Tua Buddy runs 100% on-device using the open Qwen 2.5 1.5B model. Your messages are never sent to a server.\n\n'
          'It is a warm journaling companion — not therapy, medical advice, or an emergency service.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? preset]) async {
    if (_busy) return;
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _controller.clear();

    final crisis = CrisisDetector.inspect(text);
    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      if (crisis.triggered) {
        _messages.add(
          _ChatMessage(
            text:
                'It sounds like you are carrying something really heavy right now. '
                'You do not have to go through this alone.\n\n'
                '• Emergency (India): 112\n'
                '• Tele-MANAS (24/7 free): 14416 or 1800-891-4416\n'
                '• KIRAN Helpline: 1800-599-0019\n'
                '• Vandrevala Foundation: +91 9999 666 555',
            isUser: false,
            isCrisis: true,
          ),
        );
      } else if (!_modelReady) {
        _messages.add(
          _ChatMessage(
            text: _downloading
                ? 'The on-device AI is still downloading above. I will be able to reply once it finishes — keep writing here anytime.'
                : 'To get real replies, tap Download above to install the on-device AI on your phone first. You can keep writing here anytime.',
            isUser: false,
          ),
        );
      }
    });
    _scrollToBottom();

    if (crisis.triggered) {
      _runner.resetConversation();
      return;
    }
    if (!_modelReady) return;

    final userName = ref.read(tuaStateProvider).userName;
    if (userName != _nameInChat) {
      // Name changed in Settings: start a fresh conversation so the new
      // name is used.
      _runner.resetConversation();
      _nameInChat = userName;
    }

    final reply = _ChatMessage(text: '', isUser: false);
    setState(() {
      _messages.add(reply);
      _busy = true;
    });
    _scrollToBottom();

    try {
      final response = await _engine.respond(
        userText: text,
        userName: userName,
        onPartial: (partial) {
          if (!mounted) return;
          setState(() => reply.text = partial);
          _scrollToBottom();
        },
      );
      if (!mounted) return;
      setState(() {
        if (!response.modelReady) {
          _modelReady = false;
          reply.text = 'The on-device AI is not installed on this phone yet. Tap Download above.';
        } else {
          reply.text = response.message.isEmpty
              ? 'I am here. Take your time — tell me more whenever you are ready.'
              : response.message;
        }
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        reply.text =
            'Sorry, I could not put my thoughts together just now. Please try again in a moment.';
        _busy = false;
      });
    }
    _scrollToBottom();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tua Buddy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('on-device · not therapy or medical advice', style: TextStyle(color: TuaColors.muted, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.info_outline),
                onPressed: _showLimitsModal,
              ),
            ],
          ),
        ),
        if (!_checkingModel && !_modelReady)
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.memory, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _downloading
                              ? 'Downloading ${OnDeviceRunner.modelDisplayName} (${(_downloadProgress * 100).round()}%)'
                              : 'On-device AI (${OnDeviceRunner.modelDisplayName}, about 1.6 GB)',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (!_downloading)
                        FilledButton.tonal(
                          onPressed: _startModelDownload,
                          child: Text(_downloadError == null ? 'Download' : 'Retry'),
                        ),
                    ],
                  ),
                  if (_downloading) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: _downloadProgress > 0 ? _downloadProgress : null),
                    const SizedBox(height: 6),
                    const Text(
                      'About 1.6 GB. Keep the app open and use Wi-Fi.',
                      style: TextStyle(fontSize: 12, color: TuaColors.muted),
                    ),
                  ],
                  if (_downloadError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _downloadError!,
                      style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              final thinking = !msg.isUser && msg.text.isEmpty;
              return Align(
                alignment:
                    msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  constraints: const BoxConstraints(maxWidth: 300),
                  decoration: BoxDecoration(
                    color: msg.isCrisis
                        ? Colors.red.shade50
                        : msg.isUser
                            ? TuaColors.blush
                            : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: thinking
                      ? const Text('Tua is thinking…', style: TextStyle(fontStyle: FontStyle.italic))
                      : Text(msg.text),
                ),
              );
            },
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              'I need to vent',
              'Help me calm down',
              'Just listen',
            ].map((q) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(q),
                  onPressed: _busy ? null : () => _sendMessage(q),
                ),
              );
            }).toList(),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: "Tell Tua what's on your mind...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(24)),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _busy ? null : () => _sendMessage(),
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
