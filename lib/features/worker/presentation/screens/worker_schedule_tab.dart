import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/utils/date_format.dart';
import 'package:servixo/features/orders/domain/entities/booking_order.dart';
import 'package:servixo/features/orders/presentation/cubits/orders_cubit.dart';
import '../widgets/job_card.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _weekdayLetters = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

class WorkerScheduleTab extends StatefulWidget {
  const WorkerScheduleTab({super.key});
  @override
  State<WorkerScheduleTab> createState() => _WorkerScheduleTabState();
}

class _WorkerScheduleTabState extends State<WorkerScheduleTab> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _month = DateTime(now.year, now.month);
  }

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final accepted = state.orders
                .where((o) => o.status == OrderStatus.accepted)
                .toList();
            bool hasAppointment(DateTime d) =>
                accepted.any((o) => _same(o.date, d));
            final dayOrders = accepted.where((o) => _same(o.date, _selected)).toList()
              ..sort((a, b) => kTimeSlots
                  .indexOf(a.timeSlot)
                  .compareTo(kTimeSlots.indexOf(b.timeSlot)));

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                Text(
                  'My Schedule',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: 28,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Manage your upcoming appointments.',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    color: colors.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 16),
                _calendar(colors, hasAppointment),
                const SizedBox(height: 20),
                Text(
                  formatDate(_selected),
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                if (dayOrders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'No appointments on this day.',
                        style: TextStyle(fontFamily: fontFamily),
                      ),
                    ),
                  )
                else
                  for (final o in dayOrders) _AppointmentCard(order: o),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _calendar(ColorScheme colors, bool Function(DateTime) hasAppointment) {
    final first = DateTime(_month.year, _month.month, 1);
    final lead = first.weekday % 7; // Sunday = 0
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = <int?>[
      ...List<int?>.filled(lead, null),
      for (var d = 1; d <= daysInMonth; d++) d,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '${_months[_month.month - 1]} ${_month.year}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _shift(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (final l in _weekdayLetters)
                Expanded(
                  child: Center(
                    child: Text(
                      l,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: colors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var r = 0; r < cells.length; r += 7)
            Row(
              children: [
                for (final day in cells.sublist(r, r + 7))
                  Expanded(
                    child: day == null
                        ? const SizedBox(height: 46)
                        : _DayCell(
                            day: day,
                            selected: _same(
                              DateTime(_month.year, _month.month, day),
                              _selected,
                            ),
                            isToday: _same(
                              DateTime(_month.year, _month.month, day),
                              today,
                            ),
                            hasAppointment: hasAppointment(
                              DateTime(_month.year, _month.month, day),
                            ),
                            onTap: () => setState(
                              () => _selected =
                                  DateTime(_month.year, _month.month, day),
                            ),
                          ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.circle, size: 8, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                'Appointment',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Selected date',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 12,
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.hasAppointment,
    required this.onTap,
  });
  final int day;
  final bool selected;
  final bool isToday;
  final bool hasAppointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fg = selected ? colors.surface : colors.onSurface;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 46,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? colors.primary : Colors.transparent,
              border: isToday && !selected
                  ? Border.all(color: colors.primary.withValues(alpha: 0.5))
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: fg,
                  ),
                ),
                if (hasAppointment)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.surface : colors.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.order});
  final BookingOrder order;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.timeSlot,
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${order.customerName} · ${order.title}',
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${order.address} · Accepted',
            style: TextStyle(
              fontFamily: fontFamily,
              color: colors.onSurface.withValues(alpha: 0.7),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => showJobDetails(context, order),
              child: Text(
                'Appointment Details',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}