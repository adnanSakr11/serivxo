import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/const/service_data.dart';
import 'package:servixo/core/const/service_groups.dart';
import 'package:servixo/features/assistant/presentation/widgets/chat_worker_card.dart';
import 'package:servixo/features/browse/presentation/screens/craft_group_screen.dart';
import 'package:servixo/features/home/presentation/cubits/home_cubit.dart';
import 'package:servixo/features/tools/domain/entities/tool_item.dart';
import 'package:servixo/features/tools/presentation/screens/tool_detail_screen.dart';

/// Results of the home search bar: services, professionals and tools.
/// Workers come from the governorate list HomeCubit already loaded; tools
/// are fetched once from Firestore and filtered locally.
class HomeSearchResults extends StatelessWidget {
  const HomeSearchResults({
    super.key,
    required this.query,
    required this.state,
    required this.toolsFuture,
  });
  final String query;
  final HomeState state;
  final Future<List<ToolItem>> toolsFuture;

  Widget _title(String t, ColorScheme c) => Padding(
        padding: const EdgeInsets.only(left: 8, top: 16, bottom: 8),
        child: Text(
          t,
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: c.onSurface,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final q = query.toLowerCase();

    final services = crafts.where((c) => c.toLowerCase().contains(q)).toList();
    final workers = (state.result?.matches ?? const [])
        .where((m) =>
            m.worker.name.toLowerCase().contains(q) ||
            m.worker.craft.toLowerCase().contains(q) ||
            m.worker.about.toLowerCase().contains(q))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (services.isNotEmpty) ...[
          _title('Services', colors),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in services)
                ActionChip(
                  label: Text(s),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => finishingCrafts.contains(s)
                          ? CraftGroupScreen(
                              title: 'Finishing',
                              crafts: finishingCrafts,
                              initialCraft: s,
                            )
                          : CraftGroupScreen(
                              title: 'Maintenance',
                              crafts: maintenanceCrafts,
                              initialCraft: s,
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        if (workers.isNotEmpty) ...[
          _title('Professionals', colors),
          for (final m in workers) ChatWorkerCard(match: m),
        ],
        FutureBuilder<List<ToolItem>>(
          future: toolsFuture,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final tools = (snap.data ?? const <ToolItem>[])
                .where((t) =>
                    t.name.toLowerCase().contains(q) ||
                    t.description.toLowerCase().contains(q))
                .toList();
            if (tools.isEmpty && services.isEmpty && workers.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text('No results for "$query".',
                      style: const TextStyle(fontFamily: fontFamily)),
                ),
              );
            }
            if (tools.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _title('Tools for rent', colors),
                for (final t in tools)
                  Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          t.imageUrl,
                          width: 52,
                          height: 52,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.build_outlined),
                        ),
                      ),
                      title: Text(t.name,
                          style: const TextStyle(fontFamily: fontFamily)),
                      subtitle: Text(
                        '${formatPrice(t.pricePerDay)} EGP / day • ${t.quantityAvailable} available',
                        style: const TextStyle(fontFamily: fontFamily),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ToolDetailScreen(tool: t),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}