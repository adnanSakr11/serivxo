import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';
import 'package:servixo/features/home/presentation/cubits/home_cubit.dart';
import 'package:servixo/features/home/presentation/widgets/pick_governorate.dart';
import 'package:servixo/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Must be called from a context under the HomeCubit provider.
void openAccountSettings(BuildContext context) {
  final cubit = context.read<HomeCubit>();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const AccountSettingsScreen(),
      ),
    ),
  );
}

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  Future<void> _logout() async {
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
    if (ok != true || !mounted) return;
    await context.read<AuthCubit>().signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, LoginScreen.id, (_) => false);
  }

  Future<void> _editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    // Name / photo may have changed: rebuild with the fresh FirebaseAuth user.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final user = sl<FirebaseAuth>().currentUser;
    final photoUrl = user?.photoURL;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : (user?.email?.split('@').first ?? 'User');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account', style: TextStyle(fontFamily: fontFamily)),
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: colors.primary,
                backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                    ? NetworkImage(photoUrl)
                    : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? Icon(Icons.person, size: 48, color: colors.surface)
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ),
            Center(
              child: Text(
                user?.email ?? '',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),
            const SizedBox(height: 28),
            SettingsTile(
              icon: Icons.edit_outlined,
              title: 'Edit profile',
              subtitle: 'Change your photo or name',
              onTap: _editProfile,
            ),
            SettingsTile(
              icon: Icons.location_on_outlined,
              title: 'Governorate',
              subtitle: state.governorate ?? 'Not set',
              onTap: () => pickGovernorate(context),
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
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.color,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fg = color ?? colors.onSurface;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Icon(icon, color: color ?? colors.primary),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
            color: fg,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(subtitle!, style: const TextStyle(fontFamily: fontFamily)),
        trailing: Icon(Icons.chevron_right_rounded, color: fg),
      ),
    );
  }
}