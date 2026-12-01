import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/tools/domain/entities/tool_item.dart';
import 'package:servixo/features/tools/presentation/cubit/tools_cubit.dart';
import 'package:servixo/features/tools/presentation/screens/add_tool_screen.dart';
import 'package:servixo/features/tools/presentation/screens/tool_detail_screen.dart';
import 'package:servixo/shared/presentation/widgets/app_search_bar.dart';

class ToolRentalScreen extends StatelessWidget {
  const ToolRentalScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<ToolsCubit>()..load(),
        child: const _View(),
      );
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _add(BuildContext context) async {
    final cubit = context.read<ToolsCubit>();
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddToolScreen()),
    );
    if (added == true) cubit.load();
  }

  Future<void> _open(BuildContext context, ToolItem tool) async {
    final cubit = context.read<ToolsCubit>();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ToolDetailScreen(tool: tool)),
    );
    cubit.load(); // stock may have changed
  }

  Widget _hint(String text) => ListView(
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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tool Rental',
            style: TextStyle(fontFamily: fontFamily)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add a tool'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: AppSearchBar(
              fillColor: Colors.grey[200],
              hintText: 'Search tools..',
              prefixIcon: const Icon(Icons.search_outlined),
              onChanged: context.read<ToolsCubit>().search,
            ),
          ),
          Expanded(
            child: BlocBuilder<ToolsCubit, ToolsState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final Widget body;
                if (state.failed) {
                  body = _hint('Could not load tools. Pull to retry.');
                } else if (state.visible.isEmpty) {
                  body = _hint(state.query.isEmpty
                      ? 'No tools available for rent right now.'
                      : 'No tools match "${state.query}".');
                } else {
                  body = GridView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: state.visible.length,
                    itemBuilder: (_, i) {
                      final t = state.visible[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _open(context, t),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: colors.onSurface.withValues(alpha: 0.1),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: SizedBox(
                                  width: double.infinity,
                                  child: Image.network(
                                    t.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Icon(
                                      Icons.build_outlined,
                                      size: 40,
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: fontFamily,
                                        fontWeight: FontWeight.bold,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${formatPrice(t.pricePerDay)} EGP / day',
                                      style: const TextStyle(
                                          fontFamily: fontFamily, fontSize: 13),
                                    ),
                                    Text(
                                      '${t.quantityAvailable} available',
                                      style: TextStyle(
                                        fontFamily: fontFamily,
                                        fontSize: 12,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
                return RefreshIndicator(
                  onRefresh: () => context.read<ToolsCubit>().load(),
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