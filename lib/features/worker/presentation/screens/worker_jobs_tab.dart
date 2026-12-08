import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/features/orders/domain/entities/booking_order.dart';
import 'package:servixo/features/orders/presentation/cubits/orders_cubit.dart';
import '../widgets/job_card.dart';
import '../widgets/reject_dialog.dart';

class WorkerJobsTab extends StatefulWidget {
  const WorkerJobsTab({super.key});
  @override
  State<WorkerJobsTab> createState() => _WorkerJobsTabState();
}

class _WorkerJobsTabState extends State<WorkerJobsTab> {
  OrderStatus _filter = OrderStatus.pending;

  static const _labels = {
    OrderStatus.pending: 'New',
    OrderStatus.accepted: 'Accepted',
    OrderStatus.rejected: 'Rejected',
    OrderStatus.completed: 'Completed',
    OrderStatus.cancelled: 'Cancelled',
  };

  static const _empty = {
    OrderStatus.pending: 'No new requests.',
    OrderStatus.accepted: 'No accepted jobs yet.',
    OrderStatus.rejected: 'No rejected requests.',
    OrderStatus.completed: 'No completed jobs yet.',
    OrderStatus.cancelled: 'No cancelled requests.',
  };

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final list = state.orders.where((o) => o.status == _filter).toList();
            final newCount = state.orders
                .where((o) => o.status == OrderStatus.pending)
                .length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Jobs',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your service requests and active jobs.',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          color: colors.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    children: [
                      for (final s in OrderStatus.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              s == OrderStatus.pending
                                  ? '${_labels[s]} ($newCount)'
                                  : _labels[s]!,
                            ),
                            selected: _filter == s,
                            onSelected: (_) => setState(() => _filter = s),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${list.length} ${list.length == 1 ? 'request' : 'requests'}',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                Expanded(
                  child: state.loading
                      ? const Center(child: CircularProgressIndicator())
                      : list.isEmpty
                          ? Center(
                              child: Text(
                                _empty[_filter]!,
                                style: const TextStyle(fontFamily: fontFamily),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final o = list[i];
                                final isNew = o.status == OrderStatus.pending;
                                return JobCard(
                                  order: o,
                                  busy: state.busyId == o.id,
                                  onAccept: isNew
                                      ? () =>
                                          context.read<OrdersCubit>().accept(o.id)
                                      : null,
                                  onReject:
                                      isNew ? () => rejectOrder(context, o) : null,
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}