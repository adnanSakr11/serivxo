import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import '../../../assistant/presentation/widgets/chat_worker_card.dart';
import '../cubit/workers_browse_cubit.dart';

class CraftGroupScreen extends StatelessWidget {
  const CraftGroupScreen({
    super.key,
    required this.title,
    required this.crafts,
    this.initialCraft,
  });
  final String title;
  final List<String> crafts;
  final String? initialCraft;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<WorkersBrowseCubit>()..load(),
        child: _View(title: title, crafts: crafts, initialCraft: initialCraft),
      );
}

class _View extends StatefulWidget {
  const _View({required this.title, required this.crafts, this.initialCraft});
  final String title;
  final List<String> crafts;
  final String? initialCraft;
  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  late String? _craft = widget.initialCraft;

  Widget _hint(String text) => ListView(
        // ListView so pull-to-refresh also works on empty states
        children: [
          Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: fontFamily)),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title,
            style: const TextStyle(fontFamily: fontFamily)),
      ),
      body: Column(
        children: [
          // A single service has nothing to filter by.
          if (widget.crafts.length > 1)
            SizedBox(
              height: 54,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _craft == null,
                      onSelected: (_) => setState(() => _craft = null),
                    ),
                  ),
                  for (final c in widget.crafts)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _craft == c,
                        onSelected: (_) => setState(() => _craft = c),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: BlocBuilder<WorkersBrowseCubit, WorkersBrowseState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                Widget body;
                if (state.failed) {
                  body = _hint('Could not load professionals. Pull to retry.');
                } else if (state.governorate == null) {
                  body = _hint('Choose your governorate from Home first.');
                } else {
                  final wanted =
                      _craft == null ? widget.crafts.toSet() : {_craft!};
                  final matches = state.matchesFor(wanted);
                  body = matches.isEmpty
                      ? _hint('No professionals here yet.')
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: matches.length,
                          itemBuilder: (_, i) =>
                              ChatWorkerCard(match: matches[i]),
                        );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<WorkersBrowseCubit>().load(),
                  child: body,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}