import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/assistant/presentation/cubit/chat_cubit.dart';
import 'package:servixo/features/assistant/presentation/widgets/governorate_sheet.dart';
import 'package:servixo/features/assistant/presentation/widgets/message_bubble.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});
  static const String id = 'ChatId';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ChatCubit>()..init(),
    child: const _ChatView(),
  );
}

class _ChatView extends StatefulWidget {
  const _ChatView();
  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  static const _examples = [
    'ماسورة المياه في المطبخ بتسرب',
    'باب الشقة الخشب مش بيقفل',
    'الحوض في الحمام مسدود',
    'الكهربا بتفصل كل شوية',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _pickGovernorate(BuildContext context) async {
    final cubit = context.read<ChatCubit>();
    final s = cubit.state;
    final picked = await showGovernorateSheet(
      context,
      current: s.governorate,
      suggested: s.suggestedGovernorate,
    );
    if (picked != null) cubit.setGovernorate(picked);
  }

  void _send([String? preset]) {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    context.read<ChatCubit>().send(text);
    _ctrl.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocListener<ChatCubit, ChatState>(
      // First time in: no governorate saved yet, so ask for it.
      listenWhen: (p, c) => !p.ready && c.ready && c.governorate == null,
      listener: (context, _) => _pickGovernorate(context),
      child: BlocConsumer<ChatCubit, ChatState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.error!),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
          _scrollDown();
        },
        builder: (context, state) {
          final canType = state.governorate != null;
          final itemCount = state.messages.length + (state.sending ? 1 : 0);

          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Servixo AI',
                style: TextStyle(fontFamily: fontFamily),
              ),
              actions: [
                TextButton.icon(
                  onPressed: state.ready
                      ? () => _pickGovernorate(context)
                      : null,
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: Text(
                    state.governorate ?? 'Choose area',
                    style: const TextStyle(fontFamily: fontFamily),
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: state.messages.isEmpty && !state.sending
                      ? _EmptyState(
                          examples: _examples,
                          enabled: canType,
                          onTap: _send,
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.all(16),
                          itemCount: itemCount,
                          itemBuilder: (_, i) {
                            if (i >= state.messages.length) {
                              return const _ThinkingBubble();
                            }
                            return MessageBubble(message: state.messages[i]);
                          },
                        ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _ctrl,
                            enabled: canType,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: ChatCubit.maxMessageLength,
                            buildCounter:
                                (
                                  _, {
                                  required currentLength,
                                  required isFocused,
                                  maxLength,
                                }) => null,
                            textDirection: textDirectionOf(_ctrl.text),
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _send(),
                            decoration: InputDecoration(
                              hintText: 'Describe your problem…',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: (canType && !state.sending) ? _send : null,
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.examples,
    required this.enabled,
    required this.onTap,
  });
  final List<String> examples;
  final bool enabled;
  final void Function([String?]) onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withOpacity(0.3),
                      blurRadius: 3,
                      offset: Offset(-3, 6),
                    ),
                  ],
                ),

                child: Image.asset(aiChatPic, height: 105, width: 105),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'What needs fixing?',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Describe the problem and I will explain it, tell you what you need to fix it, and recommend the right workers.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 15,
                color: colors.onSurface.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final e in examples)
                  ActionChip(
                    label: Text(e, textDirection: textDirectionOf(e)),
                    onPressed: enabled ? () => onTap(e) : null,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Thinking…', style: TextStyle(fontFamily: fontFamily)),
          ],
        ),
      ),
    );
  }
}
