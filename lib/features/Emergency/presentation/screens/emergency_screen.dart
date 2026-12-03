import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/const/service_groups.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/assistant/domain/entities/worker_summary.dart';
import 'package:servixo/features/assistant/presentation/widgets/chat_worker_card.dart';
import 'package:servixo/features/home/presentation/screens/home_screen.dart';

import '../../../browse/presentation/cubit/workers_browse_cubit.dart';
import '../../../orders/domain/entities/booking_order.dart';
import '../../../orders/presentation/cubits/booking_cubit.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<WorkersBrowseCubit>()..load()),
          BlocProvider(create: (_) => sl<BookingCubit>()),
        ],
        child: const _EmergencyView(),
      );
}

class _EmergencyView extends StatefulWidget {
  const _EmergencyView();
  @override
  State<_EmergencyView> createState() => _EmergencyViewState();
}

class _EmergencyViewState extends State<_EmergencyView> {
  final _addressCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  EmergencyType? _type;
  String? _sendingTo;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _detailsCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ));
  }

  void _send(WorkerSummary worker) {
    final address = _addressCtrl.text.trim();
    if (address.length < 5) {
      _snack('Enter your address so the worker can reach you.');
      return;
    }
    final type = _type!;
    final details = _detailsCtrl.text.trim();
    final now = DateTime.now();
    setState(() => _sendingTo = worker.uid);
    context.read<BookingCubit>().submit(
          worker: worker,
          draft: BookingDraft(
            title: 'EMERGENCY • ${type.label}',
            description: details.isEmpty ? type.label : details,
            address: address,
            date: DateTime(now.year, now.month, now.day),
            timeSlot: kAsapSlot,
          ),
        );
  }

  /// Online workers first, each group nearest first (input is already
  /// sorted by distance).
  List<WorkerMatch> _ordered(List<WorkerMatch> list) => [
      ...list.where((m) => m.worker.isAvailable && m.worker.isOnline),
      ...list.where((m) => m.worker.isAvailable && !m.worker.isOnline),
      ...list.where((m) => !m.worker.isAvailable),
    ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocListener<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state.done) {
          _snack('Urgent request sent. Follow it in Orders.',
              color: Colors.green.shade700);
          homeTabRequest.value = 3;
          Navigator.popUntil(context, (r) => r.isFirst);
        } else if (state.error != null) {
          setState(() => _sendingTo = null);
          _snack(state.error!);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Emergency',
              style: TextStyle(fontFamily: fontFamily)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'In immediate danger? Call 180 (fire) or 123 (ambulance) first.',
                      style: TextStyle(
                        fontFamily: fontFamily,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'What happened?',
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in emergencyTypes)
                  ChoiceChip(
                    avatar: Icon(t.icon, size: 18),
                    label: Text(t.label),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            if (_type != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'First step: ${_type!.tip}',
                  style: const TextStyle(fontFamily: fontFamily),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Your address',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _detailsCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Details (optional)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Nearest ${_type!.craft}s',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              BlocBuilder<WorkersBrowseCubit, WorkersBrowseState>(
                builder: (context, state) {
                  if (state.loading) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (state.failed) {
                    return TextButton(
                      onPressed: () =>
                          context.read<WorkersBrowseCubit>().load(),
                      child: const Text('Could not load workers. Try again'),
                    );
                  }
                  if (state.governorate == null) {
                    return const Text(
                      'Choose your governorate from Home first.',
                      style: TextStyle(fontFamily: fontFamily),
                    );
                  }
                  final list = _ordered(state.matchesFor({_type!.craft}));
                  if (list.isEmpty) {
                    return Text(
                      'No ${_type!.craft} available in ${state.governorate} yet.',
                      style: const TextStyle(fontFamily: fontFamily),
                    );
                  }
                  final busy = context.watch<BookingCubit>().state.busy;
                  return Column(
                    children: [
                      for (final m in list.take(8)) ...[
                        ChatWorkerCard(match: m),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: busy ? null : () => _send(m.worker),
                              icon: busy && _sendingTo == m.worker.uid
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.flash_on),
                              label: Text('Request ${m.worker.name} now'),
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}