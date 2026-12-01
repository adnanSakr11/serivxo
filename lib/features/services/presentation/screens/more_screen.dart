import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';

import '../../../home/presentation/screens/account_settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More', style: TextStyle(fontFamily: fontFamily)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsTile(
            icon: Icons.person_outline,
            title: 'Account settings',
            onTap: () => openAccountSettings(context),
          ),
          SettingsTile(
            icon: Icons.info_outline,
            title: 'About Servixo',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Servixo',
              applicationVersion: '1.0.0',
              children: const [Text('One platform, every home solution.')],
            ),
          ),
        ],
      ),
    );
  }
}