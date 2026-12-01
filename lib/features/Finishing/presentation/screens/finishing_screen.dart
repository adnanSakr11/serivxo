import 'package:flutter/material.dart';
import 'package:servixo/core/const/service_groups.dart';

import '../../../browse/presentation/screens/craft_group_screen.dart';

class FinishingScreen extends StatelessWidget {
  const FinishingScreen({super.key});

  @override
  Widget build(BuildContext context) => const CraftGroupScreen(
        title: 'Finishing',
        crafts: finishingCrafts,
      );
}