import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';
import 'package:servixo/core/utils/date_format.dart';

import '../../../orders/domain/entities/booking_order.dart';
import '../../../orders/presentation/cubits/orders_cubit.dart';
import '../../../orders/presentation/widgets/order_card.dart';
import '../../../tools/presentation/screens/tool_rental_screen.dart';

class WorkerHomeScreen extends StatelessWidget {
  const WorkerHomeScreen({super.key});
  static const String id = 'WorkerHomeId';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<OrdersCubit>()..watch(asWorker: true),
    child: const _WorkerView(),
  );
}

class _WorkerView extends StatelessWidget {
  const _WorkerView();

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _reject(BuildContext context, BookingOrder o) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _RejectDialog(),
    );
    if (reason == null || !context.mounted) return;
    context.read<OrdersCubit>().reject(o.id, reason);
  }

  Widget _empty(String text) => Center(
    child: Text(text, style: const TextStyle(fontFamily: fontFamily)),
  );

  Widget _requests(BuildContext context, OrdersState state) {
    final pending = state.orders
        .where((o) => o.status == OrderStatus.pending)
        .toList();
    if (pending.isEmpty) return _empty('No new requests.');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pending.length,
      itemBuilder: (_, i) {
        final o = pending[i];
        return OrderCard(
          order: o,
          forWorker: true,
          busy: state.busyId == o.id,
          onAccept: () => context.read<OrdersCubit>().accept(o.id),
          onReject: () => _reject(context, o),
        );
      },
    );
  }

  Widget _schedule(BuildContext context, OrdersState state) {
    final accepted =
        state.orders.where((o) => o.status == OrderStatus.accepted).toList()
          ..sort((a, b) {
            final d = a.date.compareTo(b.date);
            return d != 0
                ? d
                : kTimeSlots
                      .indexOf(a.timeSlot)
                      .compareTo(kTimeSlots.indexOf(b.timeSlot));
          });
    if (accepted.isEmpty) return _empty('No appointments yet.');

    final colors = Theme.of(context).colorScheme;
    final children = <Widget>[];
    DateTime? last;
    for (final o in accepted) {
      if (last == null || !_sameDay(last, o.date)) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              formatDate(o.date),
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: colors.onSurface,
              ),
            ),
          ),
        );
      }
      children.add(OrderCard(order: o, forWorker: true));
      last = o.date;
    }
    return ListView(padding: const EdgeInsets.all(16), children: children);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrdersCubit, OrdersState>(
      listenWhen: (p, c) => c.error != null && p.error != c.error,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      builder: (context, state) {
        final pendingCount = state.orders
            .where((o) => o.status == OrderStatus.pending)
            .length;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Servixo • Worker'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.hardware_outlined),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ToolRentalScreen()),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await context.read<AuthCubit>().signOut();
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      LoginScreen.id,
                      (_) => false,
                    );
                  },
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(text: 'Requests ($pendingCount)'),
                  const Tab(text: 'Schedule'),
                ],
              ),
            ),
            body: state.loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    children: [
                      _requests(context, state),
                      _schedule(context, state),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();
  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _ctrl.text.trim();
    if (text.length < 3) {
      setState(() => _error = 'Please write the reason');
      return;
    }
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject request'),
      content: TextField(
        controller: _ctrl,
        maxLines: 3,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Why are you rejecting this request?',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: const Text('Reject', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}
