import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/orders/presentation/cubits/orders_cubit.dart';
import 'package:servixo/features/tools/presentation/screens/tool_rental_screen.dart';
import '../cubits/worker_session_cubit.dart';
import '../widgets/worker_bottom_nav.dart';
import 'worker_home_tab.dart';
import 'worker_jobs_tab.dart';
import 'worker_more_tab.dart';
import 'worker_schedule_tab.dart';

/// Shell of the worker app: Home, Jobs, Tool Rental, Schedule, More.
class WorkerHomeScreen extends StatelessWidget {
  const WorkerHomeScreen({super.key});
  static const String id = 'WorkerHomeId';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<OrdersCubit>()..watch(asWorker: true)),
          BlocProvider(create: (_) => sl<WorkerSessionCubit>()..start()),
        ],
        child: const _WorkerShell(),
      );
}

class _WorkerShell extends StatefulWidget {
  const _WorkerShell();
  @override
  State<_WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<_WorkerShell> {
  int _index = 0;
  final Set<int> _visited = {0};

  void _select(int i) {
    if (i == _index) return;
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Widget _page(int i) => switch (i) {
        0 => WorkerHomeTab(
            onOpenJobs: () => _select(1),
            onOpenSchedule: () => _select(3),
          ),
        1 => const WorkerJobsTab(),
        2 => const ToolRentalScreen(),
        3 => const WorkerScheduleTab(),
        _ => const WorkerMoreTab(),
      };

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return MultiBlocListener(
      listeners: [
        BlocListener<OrdersCubit, OrdersState>(
          listenWhen: (p, c) => c.error != null && p.error != c.error,
          listener: (_, state) => _snack(state.error!),
        ),
        BlocListener<WorkerSessionCubit, WorkerSessionState>(
          listenWhen: (p, c) => c.error != null && p.error != c.error,
          listener: (_, state) => _snack(state.error!),
        ),
      ],
      child: PopScope(
        canPop: _index == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _select(0);
        },
        child: Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              for (var i = 0; i < 5; i++)
                _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: keyboardOpen
              ? null
              : WorkerBottomNav(index: _index, onChanged: _select),
        ),
      ),
    );
  }
}