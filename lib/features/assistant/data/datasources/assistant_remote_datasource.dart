import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart' hide ServerException;
import '../../../../core/config/app_config.dart';
import '../../../../core/const/service_data.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/assistant_reply.dart';

/// Talks to Gemini through Firebase AI Logic (no API key inside the app).
/// One instance = one conversation, so it is registered as a factory.
class AssistantRemoteDataSource {
  late final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: AppConfig.assistantModel,
    systemInstruction: Content.system(_systemPrompt),
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      temperature: 0.4,
      maxOutputTokens: 1024,
    ),
  );
  late final ChatSession _chat = _model.startChat();

  static final String _systemPrompt =
      '''
You are Servixo's home-repair assistant for customers in Egypt.
Reply in the same language the customer writes (usually Egyptian Arabic), in simple, friendly words.

For EVERY message return ONE JSON object and nothing else, with exactly these keys:
{
  "reply": string,          // what the problem most likely is and why, 2-4 short sentences. If you need more details, ask ONE clear question here.
  "craft": string | null,   // exactly one of: ${crafts.join(', ')}. Use null if the message is not a home-repair problem or you still need more info.
  "severity": "low" | "medium" | "high",
  "diy_safe": boolean,      // true only if a non-expert can fix it safely
  "tools": string[],        // tools/materials needed if the customer fixes it himself; [] when diy_safe is false
  "safety_note": string | null,  // short warning or first step (e.g. close the main water valve), otherwise null
  "needs_more_info": boolean
}

Rules:
- Never invent workers, names, prices or phone numbers.
- Electricity, gas, structural damage and ceiling or wall collapse: diy_safe=false, tools=[], and safety_note tells him to stay safe and call a professional.
- If the message is not about a home-repair problem, answer politely in "reply", craft=null, needs_more_info=false.
- Do not ask for or repeat personal data (phone, address, email).
''';

  Future<AssistantReply> send(String message) async {
    const retryDelays = [Duration(seconds: 1), Duration(seconds: 3)];

    for (var attempt = 0;; attempt++) {
      try {
        final response = await _chat.sendMessage(Content.text(message));
        return _parse(response.text);
      } catch (e, st) {
        AppLogger.e(
          'Assistant request failed (${e.runtimeType}), attempt ${attempt + 1}',
          e,
          st,
        );
        final m = e.toString().toLowerCase();

        final quota = m.contains('quota') ||
            m.contains('429') ||
            m.contains('resource_exhausted') ||
            m.contains('rate limit');
        final busy = m.contains('high demand') ||
            m.contains('overloaded') ||
            m.contains('[503]') ||
            m.contains('[500]') ||
            m.contains('unavailable');

        // Temporary overload on Google's side: wait a bit and try again.
        if (busy && attempt < retryDelays.length) {
          await Future.delayed(retryDelays[attempt]);
          continue;
        }
        if (quota || busy) throw const RateLimitException();

        if (m.contains('socketexception') ||
            m.contains('failed host lookup') ||
            m.contains('network')) {
          throw const NetworkException();
        }
        throw ServerException(e.toString());
      }
    }
  }

  AssistantReply _parse(String? raw) {
    final text = (raw ?? '').trim();
    Map<String, dynamic>? json;
    try {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start != -1 && end > start) {
        json =
            jsonDecode(text.substring(start, end + 1)) as Map<String, dynamic>;
      }
    } catch (_) {}

    if (json == null) {
      return AssistantReply(
        reply: text.isEmpty
            ? 'Sorry, I could not understand that. Try again.'
            : text,
        parsed: false,
      );
    }

    String? cleanString(Object? v) {
      final s = (v as String?)?.trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    final craft = json['craft'];
    final severity = json['severity'];
    return AssistantReply(
      reply:
          cleanString(json['reply']) ?? 'Sorry, I could not understand that.',
      // Only crafts that really exist in the app are accepted.
      craft: crafts.contains(craft) ? craft as String : null,
      severity: const ['low', 'medium', 'high'].contains(severity)
          ? severity as String
          : 'low',
      diySafe: json['diy_safe'] == true,
      tools: (json['tools'] as List?)?.whereType<String>().toList() ?? const [],
      safetyNote: cleanString(json['safety_note']),
      needsMoreInfo: json['needs_more_info'] == true,
    );
  }
}