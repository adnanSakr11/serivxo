import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';

import '../../domain/entities/worker_entities.dart';

class workerHomeCard extends StatelessWidget {
  const workerHomeCard({
    super.key,
    required this.worker,
    this.distanceKm,
    this.onTap,
  });

  final Worker worker;
  final double? distanceKm;
  final VoidCallback? onTap;

  TextDirection _dirOf(String text) {
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    return isArabic ? TextDirection.rtl : TextDirection.ltr;
  }

  Widget _buildProfileImage(ColorScheme colors) {
    final photo = worker.photoUrl?.trim() ?? '';

    if (photo.isEmpty) {
      return Icon(Icons.person_outline, color: colors.primary, size: 28);
    }

    return Image.network(
      photo,
      width: 52,
      height: 52,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.person_outline, color: colors.primary, size: 28);
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colors.primary,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final w = worker;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: colors.primary.withValues(alpha: 0.1),
                    child: ClipOval(child: _buildProfileImage(colors)),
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
                                textDirection: _dirOf(w.name),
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
                            if (w.rating != null)
                              Text(
                                '★ ${w.rating!.toStringAsFixed(1)} (${w.ratingCount})',
                                style: const TextStyle(
                                  fontFamily: fontFamily,
                                  fontSize: 13,
                                ),
                              ),

                            if (distanceKm != null)
                              Text(
                                distanceKm! < 1
                                    ? '< 1 km away'
                                    : '${distanceKm!.toStringAsFixed(1)} km away',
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

              if (w.about.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  w.about,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: _dirOf(w.about),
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
      ),
    );
  }
}
