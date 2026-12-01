import 'package:flutter/material.dart';
import 'package:servixo/core/const/service_groups.dart';
import 'package:servixo/features/browse/presentation/screens/craft_group_screen.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const CraftGroupScreen(title: 'Maintenance', crafts: maintenanceCrafts);
}
