import 'package:flutter/material.dart';
import '../../../../core/const/app_const.dart';
import '../../../worker/presentation/screens/worker_profile_screen.dart';
import '../../domain/entities/worker_summary.dart';
import 'message_bubble.dart' show textDirectionOf;

class ChatWorkerCard extends StatelessWidget {
  const ChatWorkerCard({super.key, required this.match});
  final WorkerMatch match;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final w = match.worker;
    final rating = w.averageRating;
    final distance = match.distanceKm;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: w)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.5)),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: colors.primary.withValues(alpha: 0.1),
                  backgroundImage: w.photoUrl != null
                      ? NetworkImage(w.photoUrl!)
                      : null,
                  child: w.photoUrl == null
                      ? Icon(Icons.person_outline, color: colors.primary)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              w.name,
                              overflow: TextOverflow.ellipsis,
                              textDirection: textDirectionOf(w.name),
                              style: TextStyle(
                                fontFamily: fontFamily,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          if (w.isOnline) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.circle,
                              size: 10,
                              color: Colors.green,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${w.craft} • ${w.experienceYears} yrs experience',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 13,
                          color: colors.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 12,
                        children: [
                          if (rating != null)
                            Text(
                              '★ ${rating.toStringAsFixed(1)} (${w.ratingCount})',
                              style: const TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 13,
                              ),
                            ),
                          if (distance != null)
                            Text(
                              distance < 1
                                  ? '< 1 km away'
                                  : '${distance.toStringAsFixed(1)} km away',
                              style: const TextStyle(
                                fontFamily: fontFamily,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!w.isAvailable)
              Text(
                'Unavailable now',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade800,
                ),
              ),
            if (w.about.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                w.about,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: textDirectionOf(w.about),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 13,
                  color: colors.onSurface.withValues(alpha: 0.85),
                ),
              ),
            ],
            if (w.portfolio.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: w.portfolio.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      w.portfolio[i],
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: colors.primary.withValues(alpha: 0.08),
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
