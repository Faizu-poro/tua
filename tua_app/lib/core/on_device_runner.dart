import 'dart:async';

import 'package:flutter_gemma/flutter_gemma.dart';

import 'buddy_engine.dart';

/// Real on-device LLM runner (Qwen 2.5 1.5B Instruct, via the flutter_gemma
/// plugin, which runs many model families, not only Gemma).
///
/// - Downloads the model once from Hugging Face (about 1.6 GB, public and
///   Apache-2.0 licensed, no account or token needed) and keeps it in app storage.
/// - Runs all inference on the phone. No journal text leaves the device.
class OnDeviceRunner implements OnDeviceLlmRunner {
  OnDeviceRunner._();

  static final OnDeviceRunner instance = OnDeviceRunner._();

  /// Qwen 2.5 1.5B Instruct, 8-bit, MediaPipe .task format (about 1.6 GB).
  /// Public repo: no Hugging Face login or token required.
  static const String modelUrl =
      'https://huggingface.co/litert-community/Qwen2.5-1.5B-Instruct/resolve/main/'
      'Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.task';

  static const String modelFileName =
      'Qwen2.5-1.5B-Instruct_multi-prefill-seq_q8_ekv4096.task';

  static const String modelDisplayName = 'Qwen 2.5 1.5B';

  // Context window for the model and how many exchanges to keep before
  // starting a fresh conversation (keeps memory and latency reasonable).
  static const int _contextTokens = 2048;
  static const int _maxTurnsPerChat = 6;

  InferenceModel? _model;
  InferenceChat? _chat;
  Future<void>? _loading;
  int _turns = 0;

  @override
  Future<bool> isModelReady() async {
    try {
      return await FlutterGemma.isModelInstalled(modelFileName);
    } catch (_) {
      return false;
    }
  }

  /// Downloads the model and emits progress from 0.0 to 1.0.
  /// Errors (for example no network) are emitted as stream errors.
  @override
  Stream<double> ensureModelDownloaded() {
    final controller = StreamController<double>();

    () async {
      try {
        if (await isModelReady()) {
          controller.add(1.0);
          return;
        }

        await FlutterGemma.installModel(modelType: ModelType.qwen)
            .fromNetwork(modelUrl)
            .withProgress((progress) {
          if (!controller.isClosed) {
            controller.add((progress / 100).clamp(0.0, 1.0).toDouble());
          }
        }).install();

        controller.add(1.0);
      } catch (e, st) {
        controller.addError(e, st);
      } finally {
        await controller.close();
      }
    }();

    return controller.stream;
  }

  Future<void> _ensureLoaded() {
    return _loading ??= _load();
  }

  Future<void> _load() async {
    try {
      _model = await FlutterGemma.getActiveModel(
        maxTokens: _contextTokens,
        preferredBackend: PreferredBackend.cpu,
      );
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  @override
  Future<String> generate({
    required String systemPrompt,
    required String userPrompt,
    int maxTokens = 140,
    void Function(String partial)? onPartial,
  }) async {
    await _ensureLoaded();

    var firstMessage = false;
    if (_chat == null || _turns >= _maxTurnsPerChat) {
      // Older flutter_gemma versions have no systemInstruction parameter, so
      // the instructions are sent at the start of each new conversation.
      _chat = await _model!.createChat(
        modelType: ModelType.qwen,
        temperature: 0.8,
        topK: 40,
        topP: 0.95,
      );
      _turns = 0;
      firstMessage = true;
    }
    final chat = _chat!;

    final prompt =
        firstMessage ? '$systemPrompt\n\n$userPrompt' : userPrompt;
    await chat.addQueryChunk(Message.text(text: prompt, isUser: true));

    final buffer = StringBuffer();
    await for (final response in chat.generateChatResponseAsync()) {
      if (response is TextResponse) {
        buffer.write(response.token);
        onPartial?.call(_clean(buffer.toString()));
      }
    }
    _turns++;
    return _clean(buffer.toString());
  }

  /// Starts a fresh conversation next time (for example after a crisis reply).
  void resetConversation() {
    _chat = null;
    _turns = 0;
  }

  String _clean(String raw) {
    return raw
        .replaceAll('<end_of_turn>', '')
        .replaceAll('<start_of_turn>', '')
        .replaceAll('<bos>', '')
        .replaceAll('<|im_end|>', '')
        .replaceAll('<|im_start|>', '')
        .replaceAll('<|endoftext|>', '')
        .trim();
  }
}
