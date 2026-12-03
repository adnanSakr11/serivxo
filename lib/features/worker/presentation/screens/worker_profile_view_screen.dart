import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/features/assistant/presentation/widgets/message_bubble.dart'
    show textDirectionOf;
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/profile/presentation/screens/edit_profile_screen.dart';
import '../cubits/worker_session_cubit.dart';

/// Pushes the profile screen while sharing the WorkerSessionCubit with it
/// (pushed routes are not under the shell's BlocProvider).
void openWorkerProfile(BuildContext context) {
  final cubit = context.read<WorkerSessionCubit>();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const WorkerProfileViewScreen(),
      ),
    ),
  );
}

class WorkerProfileViewScreen extends StatelessWidget {
  const WorkerProfileViewScreen({super.key});

  Widget _card(ColorScheme colors, Widget child) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
        ),
        child: child,
      );

  void _openImage(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(child: Image.network(url)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Professional Profile',
          style: TextStyle(fontFamily: fontFamily),
        ),
      ),
      body: BlocBuilder<WorkerSessionCubit, WorkerSessionState>(
        builder: (context, s) {
          if (s.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final rating = s.averageRating;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                'Build trust with every detail.',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 14),
              _card(
                colors,
                Row(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: colors.primary.withValues(alpha: 0.1),
                      backgroundImage: s.photoUrl != null
                          ? NetworkImage(s.photoUrl!)
                          : null,
                      child: s.photoUrl == null
                          ? Icon(Icons.person_outline,
                              size: 40, color: colors.primary)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            textDirection: textDirectionOf(s.name),
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.craft,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              color: colors.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            rating == null
                                ? 'No reviews yet'
                                : '★ ${rating.toStringAsFixed(1)} · ${s.ratingCount} reviews',
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.isAvailable ? '● Available' : '● Unavailable now',
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 13,
                              color: s.isAvailable
                                  ? Colors.green.shade700
                                  : Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AuthButton(
                text: 'Edit Professional Information',
                fontSize: 16,
                backgroundColor: colors.primary,
                textColor: colors.surface,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                ),
              ),
              const SizedBox(height: 18),
              _card(
                colors,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About ${s.firstName}',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${s.experienceYears} years of experience',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.about.isEmpty ? 'No description yet.' : s.about,
                      textDirection: textDirectionOf(s.about),
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 15,
                        color: colors.onSurface.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (s.phone.isNotEmpty)
                      Text('Phone · ${s.phone}',
                          style: const TextStyle(fontFamily: fontFamily)),
                    if (s.email.isNotEmpty)
                      Text('Email · ${s.email}',
                          style: const TextStyle(fontFamily: fontFamily)),
                  ],
                ),
              ),
              _card(
                colors,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Previous work',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (s.portfolio.isEmpty)
                      const Text('No photos yet.',
                          style: TextStyle(fontFamily: fontFamily))
                    else
                      SizedBox(
                        height: 100,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: s.portfolio.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) => GestureDetector(
                            onTap: () => _openImage(context, s.portfolio[i]),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.network(
                                s.portfolio[i],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 100,
                                  height: 100,
                                  color: colors.primary.withValues(alpha: 0.08),
                                  child: Icon(Icons.broken_image_outlined,
                                      color: colors.primary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}