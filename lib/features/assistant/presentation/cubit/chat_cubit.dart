import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../domain/entities/assistant_reply.dart';
import '../../domain/entities/worker_summary.dart';
import '../../domain/usecases/assistant_usecases.dart';

class ChatMessage extends Equatable {
  final int id;
  final bool fromUser;
  final String text;
  final AssistantReply? reply;
  final WorkersSearchResult? search;
  final bool searching;
  final bool searchFailed;

  const ChatMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    this.reply,
    this.search,
    this.searching = false,
    this.searchFailed = false,
  });

  ChatMessage copyWith({
    WorkersSearchResult? search,
    bool? searching,
    bool? searchFailed,
  }) =>
      ChatMessage(
        id: id,
        fromUser: fromUser,
        text: text,
        reply: reply,
        search: search ?? this.search,
        searching: searching ?? this.searching,
        searchFailed: searchFailed ?? this.searchFailed,
      );

  @override
  List<Object?> get props =>
      [id, fromUser, text, reply, search, searching, searchFailed];
}

class ChatState extends Equatable {
  /// true once the customer's governorate/location were loaded.
  final bool ready;
  final bool sending;
  final List<ChatMessage> messages;
  final String? governorate;
  final double? lat;
  final double? lng;
  final String? error;

  const ChatState({
    this.ready = false,
    this.sending = false,
    this.messages = const [],
    this.governorate,
    this.lat,
    this.lng,
    this.error,
  });

  String? get suggestedGovernorate =>
      (lat != null && lng != null) ? nearestGovernorate(lat!, lng!) : null;

  // `error` is intentionally not carried over: any new state clears it.
  ChatState copyWith({
    bool? ready,
    bool? sending,
    List<ChatMessage>? messages,
    String? governorate,
    double? lat,
    double? lng,
    String? error,
  }) =>
      ChatState(
        ready: ready ?? this.ready,
        sending: sending ?? this.sending,
        messages: messages ?? this.messages,
        governorate: governorate ?? this.governorate,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        error: error,
      );

  @override
  List<Object?> get props =>
      [ready, sending, messages, governorate, lat, lng, error];
}

class ChatCubit extends Cubit<ChatState> {
  final AskAssistantUseCase _ask;
  final FindWorkersUseCase _findWorkers;
  final GetCustomerContextUseCase _getContext;
  final SaveGovernorateUseCase _saveGovernorate;

  static const int maxMessageLength = 600;

  ChatCubit({
    required AskAssistantUseCase askUseCase,
    required FindWorkersUseCase findWorkersUseCase,
    required GetCustomerContextUseCase getContextUseCase,
    required SaveGovernorateUseCase saveGovernorateUseCase,
  })  : _ask = askUseCase,
        _findWorkers = findWorkersUseCase,
        _getContext = getContextUseCase,
        _saveGovernorate = saveGovernorateUseCase,
        super(const ChatState());

  Future<void> init() async {
    final result = await _getContext();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(ready: true, error: failure.message)),
      (c) => emit(state.copyWith(
        ready: true,
        governorate: c.governorate,
        lat: c.lat,
        lng: c.lng,
      )),
    );
  }

  Future<void> setGovernorate(String governorate) async {
    emit(state.copyWith(governorate: governorate));
    final result = await _saveGovernorate(governorate);
    if (isClosed) return;
    result.fold((f) => emit(state.copyWith(error: f.message)), (_) {});
  }

  Future<void> send(String raw) async {
    var text = raw.trim();
    if (text.isEmpty || state.sending) return;
    if (state.governorate == null) {
      emit(state.copyWith(error: 'Choose your governorate first.'));
      return;
    }
    if (text.length > maxMessageLength) text = text.substring(0, maxMessageLength);

    emit(state.copyWith(
      sending: true,
      messages: [
        ...state.messages,
        ChatMessage(id: state.messages.length, fromUser: true, text: text),
      ],
    ));

    final result = await _ask(text);
    if (isClosed) return;

    await result.fold(
      (failure) async => emit(state.copyWith(sending: false, error: failure.message)),
      (reply) async {
        final shouldSearch = reply.craft != null && !reply.needsMoreInfo;
        final message = ChatMessage(
          id: state.messages.length,
          fromUser: false,
          text: reply.reply,
          reply: reply,
          searching: shouldSearch,
        );
        emit(state.copyWith(
          sending: false,
          messages: [...state.messages, message],
        ));
        if (shouldSearch) await _search(message.id, reply.craft!);
      },
    );
  }

  Future<void> _search(int messageId, String craft) async {
    final result = await _findWorkers(
      craft: craft,
      governorate: state.governorate!,
      lat: state.lat,
      lng: state.lng,
    );
    if (isClosed) return;

    ChatMessage update(ChatMessage m) => result.fold(
          (_) => m.copyWith(searching: false, searchFailed: true),
          (search) => m.copyWith(searching: false, search: search),
        );

    emit(state.copyWith(
      messages: [
        for (final m in state.messages) m.id == messageId ? update(m) : m,
      ],
    ));
  }
}
