import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/chat_message.dart';
import '../providers/ai_chat_providers.dart';

const _kQuickPrompts = [
  'Tips mengatur jadwal kuliah',
  'Cara mengisi KRS di kampus',
  'Tips mencari info beasiswa',
];

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = preset ?? _inputController.text;
    if (preset == null) _inputController.clear();
    await ref.read(aiChatProvider.notifier).send(text);
    if (!mounted || !_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 120,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  Future<void> _openApiKeyDialog() async {
    final key = await showDialog<String>(
      context: context,
      builder: (_) => const _ApiKeyDialog(),
    );
    if (key == null || !mounted) return;
    if (key.isEmpty) {
      await ref.read(aiChatProvider.notifier).clearApiKey();
    } else {
      await ref.read(aiChatProvider.notifier).saveApiKey(key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(aiChatProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten AI Kampus'),
        actions: [
          Tooltip(
            message: 'Mode offline fallback',
            child: Switch(
              value: chat.forceOffline,
              onChanged: (v) =>
                  ref.read(aiChatProvider.notifier).setForceOffline(v),
            ),
          ),
          IconButton(
            tooltip: 'Pengaturan API Key',
            icon: const Icon(Icons.key_outlined),
            onPressed: _openApiKeyDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _StatusStrip(
            remainingQuota: chat.remainingQuota,
            forceOffline: chat.forceOffline,
            notice: chat.lastNotice,
          ),
          Expanded(
            child: chat.messages.isEmpty
                ? _WelcomeSuggestions(onPick: _send)
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: chat.messages.length,
                    itemBuilder: (_, i) =>
                        _ChatBubble(message: chat.messages[i]),
                  ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: scheme.surfaceContainerLowest,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('ai_chat_input'),
                      controller: _inputController,
                      enabled: !chat.isSending,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya asisten kampus...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    key: const Key('ai_chat_send'),
                    tooltip: 'Kirim',
                    onPressed: chat.isSending ? null : () => _send(),
                    icon: chat.isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.remainingQuota,
    required this.forceOffline,
    this.notice,
  });

  final int remainingQuota;
  final bool forceOffline;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: forceOffline
          ? scheme.errorContainer
          : scheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            forceOffline
                ? 'Mode offline aktif (menggunakan jawaban fallback lokal)'
                : 'Privasi aktif: NIK, HP, email disensor otomatis | Kuota: $remainingQuota',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (notice != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                notice!,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: scheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _WelcomeSuggestions extends StatelessWidget {
  const _WelcomeSuggestions({required this.onPick});

  final Future<void> Function(String text) onPick;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 44),
            const SizedBox(height: 8),
            const Text(
              'Tanyakan info akademik atau jadwal kampus.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final prompt in _kQuickPrompts)
                  ActionChip(
                    label: Text(prompt),
                    onPressed: () => onPick(prompt),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatRole.user;
    final scheme = Theme.of(context).colorScheme;
    final bg = isUser
        ? scheme.primaryContainer
        : message.isFallback
        ? scheme.tertiaryContainer
        : scheme.surfaceContainerHigh;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text.isEmpty && message.isStreaming
                  ? 'Mengetik...'
                  : message.text,
            ),
            if (!isUser && (message.fromCache || message.isFallback))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  message.fromCache ? 'Dari cache lokal' : 'Fallback offline',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ApiKeyDialog extends StatefulWidget {
  const _ApiKeyDialog();

  @override
  State<_ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<_ApiKeyDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API Key Gemini'),
      content: TextField(
        controller: _controller,
        obscureText: true,
        decoration: const InputDecoration(
          labelText: 'Masukkan API key',
          hintText: 'Disimpan di FlutterSecureStorage',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: const Text('Hapus Key'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
