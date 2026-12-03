import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../../assistant/presentation/widgets/message_bubble.dart'
    show textDirectionOf;
import '../../../orders/domain/entities/booking_order.dart';
import '../../../orders/domain/repo/orders_repository.dart';
import '../../../orders/presentation/screens/booking_form_screen.dart';

class WorkerProfileScreen extends StatelessWidget {
  const WorkerProfileScreen({super.key, required this.worker});
  final WorkerSummary worker;

  Widget _title(String t, ColorScheme colors) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Text(
          t,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: colors.onSurface,
          ),
        ),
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
    final rating = worker.averageRating;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontFamily: fontFamily)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 54,
              backgroundColor: colors.primary.withValues(alpha: 0.1),
              backgroundImage: worker.photoUrl != null
                  ? NetworkImage(worker.photoUrl!)
                  : null,
              child: worker.photoUrl == null
                  ? Icon(Icons.person_outline, size: 54, color: colors.primary)
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  worker.name,
                  textDirection: textDirectionOf(worker.name),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: colors.onSurface,
                  ),
                ),
              ),
              if (worker.isOnline) ...[
                const SizedBox(width: 8),
                const Icon(Icons.circle, size: 12, color: Colors.green),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '${worker.craft} • ${worker.experienceYears} yrs experience',
              style: TextStyle(
                fontFamily: fontFamily,
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                rating == null
                    ? 'No reviews yet'
                    : '${rating.toStringAsFixed(1)} (${worker.ratingCount} reviews)',
                style: const TextStyle(fontFamily: fontFamily, fontSize: 15),
              ),
            ],
          ),
          if (worker.phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.phone_outlined, size: 18, color: colors.primary),
                const SizedBox(width: 6),
                SelectableText(
                  worker.phone,
                  style: const TextStyle(fontFamily: fontFamily, fontSize: 16),
                ),
              ],
            ),
          ],
          if (worker.about.isNotEmpty) ...[
            _title('About', colors),
            Text(
              worker.about,
              textDirection: textDirectionOf(worker.about),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 15,
                color: colors.onSurface.withValues(alpha: 0.9),
              ),
            ),
          ],
          if (worker.portfolio.isNotEmpty) ...[
            _title('Previous work', colors),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: worker.portfolio.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _openImage(context, worker.portfolio[i]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      worker.portfolio[i],
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 110,
                        height: 110,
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
          _title('Customer feedback', colors),
          _Reviews(workerId: worker.uid),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: AuthButton(
  text: worker.isAvailable ? 'Book a visit' : 'Currently unavailable',
  backgroundColor: worker.isAvailable ? colors.primary : Colors.grey,
  textColor: colors.surface,
  onTap: worker.isAvailable
      ? () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BookingFormScreen(worker: worker)),
          )
      : null,
),
        ),
      ),
    );
  }
}

class _Reviews extends StatefulWidget {
  const _Reviews({required this.workerId});
  final String workerId;
  @override
  State<_Reviews> createState() => _ReviewsState();
}

class _ReviewsState extends State<_Reviews> {
  late Future<List<WorkerReview>> _future =
      sl<OrdersRepository>().reviews(widget.workerId);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FutureBuilder<List<WorkerReview>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return Row(
            children: [
              const Text('Could not load feedback.',
                  style: TextStyle(fontFamily: fontFamily)),
              TextButton(
                onPressed: () => setState(() {
                  _future = sl<OrdersRepository>().reviews(widget.workerId);
                }),
                child: const Text('Retry'),
              ),
            ],
          );
        }
        final reviews = snap.data ?? const [];
        if (reviews.isEmpty) {
          return Text(
            'No feedback yet.',
            style: TextStyle(
              fontFamily: fontFamily,
              color: colors.onSurface.withValues(alpha: 0.7),
            ),
          );
        }
        return Column(
          children: [
            for (final r in reviews)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.customerName,
                            style: const TextStyle(
                              fontFamily: fontFamily,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.star_rounded,
                            size: 18, color: Colors.amber),
                        Text(r.rating.toStringAsFixed(1),
                            style: const TextStyle(fontFamily: fontFamily)),
                      ],
                    ),
                    if (r.comment.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        r.comment,
                        textDirection: textDirectionOf(r.comment),
                        style: const TextStyle(fontFamily: fontFamily),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}