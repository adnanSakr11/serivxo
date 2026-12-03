import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/utils/date_format.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/orders/domain/entities/booking_order.dart';
import 'package:servixo/features/orders/presentation/cubits/orders_cubit.dart';
import '../cubits/worker_session_cubit.dart';
import '../widgets/job_card.dart';
import '../widgets/reject_dialog.dart';
import 'worker_profile_view_screen.dart';

class WorkerHomeTab extends StatelessWidget {
  const WorkerHomeTab({
    super.key,
    required this.onOpenJobs,
    required this.onOpenSchedule,
  });
  final VoidCallback onOpenJobs;
  final VoidCallback onOpenSchedule;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<WorkerSessionCubit, WorkerSessionState>(
          builder: (context, session) {
            if (session.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            return BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, orders) {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                final pending = orders.orders
                    .where((o) => o.status == OrderStatus.pending)
                    .toList();
                final accepted = orders.orders
                    .where((o) => o.status == OrderStatus.accepted)
                    .toList();
                final todayCount =
                    accepted.where((o) => _sameDay(o.date, today)).length;
                final upcoming =
                    accepted.where((o) => !o.date.isBefore(today)).toList()
                      ..sort((a, b) {
                        final d = a.date.compareTo(b.date);
                        return d != 0
                            ? d
                            : kTimeSlots
                                .indexOf(a.timeSlot)
                                .compareTo(kTimeSlots.indexOf(b.timeSlot));
                      });

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    _header(context, session, colors),
                    const SizedBox(height: 16),
                    _availabilityCard(context, session, colors),
                    const SizedBox(height: 16),
                    if (!session.isAvailable) ...[
                      _WhiteButton(text: 'View Schedule', onTap: onOpenSchedule),
                      const SizedBox(height: 12),
                      _WhiteButton(
                        text: 'Manage Professional Profile',
                        onTap: () => openWorkerProfile(context),
                      ),
                    ] else ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.description_outlined,
                                value: '${pending.length}',
                                label: 'New Requests',
                                sub: 'Waiting for your reply',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.star_border_rounded,
                                value: session.averageRating == null
                                    ? '—'
                                    : '${session.averageRating!.toStringAsFixed(1)} / 5',
                                label: 'Average Rating',
                                sub: '${session.ratingCount} customer reviews',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _StatCard(
                                icon: Icons.today_outlined,
                                value: '$todayCount',
                                label: "Today's Appointments",
                                sub: 'Scheduled for today',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatCard(
                                icon: Icons.check_circle_outline,
                                value: '${accepted.length}',
                                label: 'Accepted Jobs',
                                sub: 'Booked with you',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SectionHeader(
                        title: 'New Job Requests',
                        action: 'View All →',
                        onAction: onOpenJobs,
                      ),
                      if (orders.loading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (pending.isEmpty)
                        const _Hint('No new requests right now.')
                      else
                        for (final o in pending.take(2))
                          JobCard(
                            order: o,
                            busy: orders.busyId == o.id,
                            onAccept: () =>
                                context.read<OrdersCubit>().accept(o.id),
                            onReject: () => rejectOrder(context, o),
                          ),
                      const SizedBox(height: 8),
                      const _SectionHeader(title: 'Upcoming Appointments'),
                      if (!orders.loading && upcoming.isEmpty)
                        const _Hint('No upcoming appointments.')
                      else
                        for (final o in upcoming.take(3))
                          _AppointmentTile(order: o),
                      const SizedBox(height: 4),
                      _WhiteButton(text: 'View Schedule', onTap: onOpenSchedule),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    WorkerSessionState session,
    ColorScheme colors,
  ) {
    final photo = session.photoUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset(appLogo, height: 40, width: 40),
            const SizedBox(width: 8),
            Text(
              'Servixo',
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: colors.onSurface,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => openWorkerProfile(context),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: colors.primary,
                backgroundImage: photo != null ? NetworkImage(photo) : null,
                child: photo == null
                    ? Icon(Icons.person, color: colors.surface)
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          '$_greeting, ${session.firstName}!',
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your next great job starts here.',
          style: TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            color: colors.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _availabilityCard(
    BuildContext context,
    WorkerSessionState session,
    ColorScheme colors,
  ) {
    final cubit = context.read<WorkerSessionCubit>();

    if (!session.isAvailable) {
      return _Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "You're offline",
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 26,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'New requests are paused. Your accepted appointments remain in your schedule. Customers see that you are unavailable.',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 15,
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Your Availability',
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Offline – Not Accepting New Jobs',
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 14),
            AuthButton(
              text: 'Go Online',
              backgroundColor: colors.primary,
              textColor: colors.surface,
              onTap: () => cubit.setAvailable(true),
            ),
          ],
        ),
      );
    }

    return _Panel(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Availability',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.circle, size: 14, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    Text(
                      'Online',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Accepting New Jobs',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: true,
            activeThumbColor: Colors.white,
            activeTrackColor: colors.primary,
            onChanged: (v) => cubit.setAvailable(v),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.sub,
  });
  final IconData icon;
  final String value;
  final String label;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              color: colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: colors.onSurface,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              child: Text(
                action!,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(text, style: const TextStyle(fontFamily: fontFamily)),
        ),
      );
}

class _AppointmentTile extends StatelessWidget {
  const _AppointmentTile({required this.order});
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: () => showJobDetails(context, order),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${order.customerName} · ${order.title}',
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${formatDate(order.date)} · ${order.timeSlot}',
              style: TextStyle(
                fontFamily: fontFamily,
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${order.address} · Accepted',
              style: TextStyle(
                fontFamily: fontFamily,
                color: colors.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhiteButton extends StatelessWidget {
  const _WhiteButton({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: colors.primary,
          ),
        ),
      ),
    );
  }
}