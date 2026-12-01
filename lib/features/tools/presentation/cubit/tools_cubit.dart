import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/tools_repository.dart';
import '../../domain/entities/tool_item.dart';

class ToolsState extends Equatable {
  final bool loading;
  final bool failed;
  final List<ToolItem> tools;
  final String query;

  const ToolsState({
    this.loading = true,
    this.failed = false,
    this.tools = const [],
    this.query = '',
  });

  List<ToolItem> get visible {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return tools;
    return tools
        .where((t) =>
            t.name.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q))
        .toList();
  }

  @override
  List<Object?> get props => [loading, failed, tools, query];
}

class ToolsCubit extends Cubit<ToolsState> {
  final ToolsRepository _repo;
  ToolsCubit({required ToolsRepository repo})
      : _repo = repo,
        super(const ToolsState());

  Future<void> load() async {
    emit(ToolsState(query: state.query));
    try {
      final tools = await _repo.fetchAvailable();
      if (!isClosed) emit(ToolsState(loading: false, tools: tools, query: state.query));
    } catch (_) {
      if (!isClosed) emit(ToolsState(loading: false, failed: true, query: state.query));
    }
  }

  void search(String q) => emit(ToolsState(
        loading: state.loading,
        failed: state.failed,
        tools: state.tools,
        query: q,
      ));
}