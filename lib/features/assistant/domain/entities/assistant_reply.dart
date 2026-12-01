import 'package:equatable/equatable.dart';

/// Structured answer of the AI assistant. The AI only diagnoses the problem
/// and picks a [craft]; matching workers is done from Firestore.
class AssistantReply extends Equatable {
  final String reply;

  /// One of `crafts` (service_data.dart) or null when no craft applies yet.
  final String? craft;

  /// low | medium | high
  final String severity;
  final bool diySafe;
  final List<String> tools;
  final String? safetyNote;
  final bool needsMoreInfo;
  final bool parsed;

  const AssistantReply({
    required this.reply,
    this.craft,
    this.severity = 'low',
    this.diySafe = false,
    this.tools = const [],
    this.safetyNote,
    this.needsMoreInfo = false,
    this.parsed = true,
  });

  @override
  List<Object?> get props => [
        reply,
        craft,
        severity,
        diySafe,
        tools,
        safetyNote,
        needsMoreInfo,
        parsed,
      ];
}