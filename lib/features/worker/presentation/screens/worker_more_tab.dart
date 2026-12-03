import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';
import 'package:servixo/features/home/presentation/screens/account_settings_screen.dart'
    show SettingsTile;
import 'worker_profile_view_screen.dart';

class WorkerMoreTab extends StatelessWidget {
  const WorkerMoreTab({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AuthCubit>().signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, LoginScreen.id, (_) => false);
  }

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
            icon: Icons.badge_outlined,
            title: 'Professional Profile',
            subtitle: 'Photo, name, about and previous work',
            onTap: () => openWorkerProfile(context),
          ),
          SettingsTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications & location',
            subtitle: 'Manage app permissions',
            onTap: openAppSettings,
          ),
          SettingsTile(
            icon: Icons.logout_rounded,
            title: 'Log out',
            color: Colors.red,
            onTap: () => _logout(context),
          ),
        ],
      ),
    );
  }
}