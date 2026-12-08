import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/const/service_data.dart';
import 'package:servixo/features/browse/presentation/screens/craft_group_screen.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static const _icons = <String, IconData>{
    'Plumber': Icons.plumbing,
    'Carpenter': Icons.carpenter,
    'Electrician': Icons.electrical_services,
    'Painter': Icons.format_paint,
    'AC Technician': Icons.ac_unit,
    'Tiler': Icons.grid_view,
    'Mason': Icons.foundation,
    'Gypsum & Decor': Icons.home_work_outlined,
    'Aluminum': Icons.window,
    'Blacksmith': Icons.hardware,
    'Appliance Repair': Icons.kitchen,
    'Cleaner': Icons.cleaning_services,
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Services', style: TextStyle(fontFamily: fontFamily)),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.9,
        ),
        itemCount: crafts.length,
        itemBuilder: (_, i) {
          final craft = crafts[i];
          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CraftGroupScreen(
                  title: craft,
                  crafts: [craft],
                  initialCraft: craft,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: colors.onSurface.withValues(alpha: 0.1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                    child: Icon(
                      _icons[craft] ?? Icons.build_outlined,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    craft,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}