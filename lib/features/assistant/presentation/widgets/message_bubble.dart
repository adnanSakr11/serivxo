import 'package:flutter/material.dart';
import '../../../../core/const/app_const.dart';
import '../../domain/entities/assistant_reply.dart';
import '../../domain/entities/worker_summary.dart';
import '../cubit/chat_cubit.dart';
import 'worker_card.dart';

/// Arabic text must be laid out right-to-left, Flutter doesn't guess it.
TextDirection textDirectionOf(String text) =>
    RegExp(r'[\u0600-\u06FF]').hasMatch(text)
        ? TextDirection.rtl
        : TextDirection.ltr;

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) =>
      message.fromUser ? _UserBubble(text: message.text) : _AssistantBubble(message: message);
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 50),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          text,
          textDirection: textDirectionOf(text),
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            color: colors.surface,
          ),
        ),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reply = message.reply;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, right: 24),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              textDirection: textDirectionOf(message.text),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 16,
                color: colors.onSurface,
              ),
            ),
            if (reply != null && reply.craft != null) ...[
              const SizedBox(height: 10),
              _Tags(reply: reply),
            ],
            if (reply != null && reply.diySafe && reply.tools.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SectionTitle('Tools you need'),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final t in reply.tools) Chip(label: Text(t))],
              ),
            ],
            if (reply?.safetyNote != null) ...[
              const SizedBox(height: 12),
              _SafetyNote(note: reply!.safetyNote!),
            ],
            if (message.searching) ...[
              const SizedBox(height: 14),
              Row(
                children: const [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 10),
                  Text('Finding workers near you…',
                      style: TextStyle(fontFamily: fontFamily)),
                ],
              ),
            ],
            if (message.searchFailed) ...[
              const SizedBox(height: 14),
              const Text(
                "Couldn't load workers right now. Please try again.",
                style: TextStyle(fontFamily: fontFamily, color: Colors.red),
              ),
            ],
            if (message.search != null) ...[
              const SizedBox(height: 14),
              _WorkersSection(result: message.search!, craft: reply?.craft),
            ],
          ],
        ),
      ),
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags({required this.reply});
  final AssistantReply reply;

  @override
  Widget build(BuildContext context) {
    final severityColor = switch (reply.severity) {
      'high' => Colors.red.shade700,
      'medium' => Colors.orange.shade800,
      _ => Colors.green.shade700,
    };
    final severityLabel = switch (reply.severity) {
      'high' => 'Urgent',
      'medium' => 'Medium',
      _ => 'Minor',
    };
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _Tag(label: severityLabel, color: severityColor),
        _Tag(
          label: reply.diySafe ? 'Safe to DIY' : 'Call a professional',
          color: reply.diySafe ? Colors.green.shade700 : Colors.red.shade700,
        ),
        _Tag(label: reply.craft!, color: Theme.of(context).colorScheme.primary),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      );
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote({required this.note});
  final String note;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.orange.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note,
                textDirection: textDirectionOf(note),
                style: const TextStyle(fontFamily: fontFamily, fontSize: 14),
              ),
            ),
          ],
        ),
      );
}

class _WorkersSection extends StatelessWidget {
  const _WorkersSection({required this.result, this.craft});
  final WorkersSearchResult result;
  final String? craft;

  String get _heading {
    if (result.radiusKm == 10) return 'Recommended ${craft ?? 'workers'} near you';
    if (result.radiusKm != null) {
      return 'No one within 10 km, showing workers within ${result.radiusKm} km';
    }
    return result.hasDistances
        ? 'No one within 50 km, showing workers in your governorate'
        : 'Recommended ${craft ?? 'workers'} in your governorate';
  }

  @override
  Widget build(BuildContext context) {
    if (result.isEmpty) {
      return const Text(
        'No workers for this service in your governorate yet.',
        style: TextStyle(fontFamily: fontFamily),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(_heading),
        for (final m in result.matches) WorkerCard(match: m),
      ],
    );
  }
}
