import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/assistant/presentation/screens/chat_screen.dart';
import 'package:servixo/features/home/presentation/cubits/home_cubit.dart';
import 'package:servixo/features/home/presentation/screens/home_tab.dart';
import 'package:servixo/features/home/presentation/widgets/app_bottom_nav.dart';
import 'package:servixo/features/services/presentation/screens/services_screen.dart';

import '../../../orders/presentation/screens/orders_screen.dart';
import '../../../services/presentation/screens/more_screen.dart';

/// Other screens (e.g. booking confirmation) set this to switch the home tab.
final ValueNotifier<int?> homeTabRequest = ValueNotifier<int?>(null);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const String id = 'HomeId';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<HomeCubit>()..load(),
    child: const _HomeShell(),
  );
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();
  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  static const _chatIndex = 2;
  int _index = 0;
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    homeTabRequest.addListener(_onTabRequest);
  }

  @override
  void dispose() {
    homeTabRequest.removeListener(_onTabRequest);
    super.dispose();
  }

  void _onTabRequest() {
    final i = homeTabRequest.value;
    if (i == null) return;
    homeTabRequest.value = null;
    _select(i);
  }

  void _select(int i) {
    if (i == _index) return;
    // The governorate may have changed in the chat or in settings.
    if (i == 0) context.read<HomeCubit>().load(silent: true);
    setState(() {
      _index = i;
      _visited.add(i);
    });
  }

  Widget _page(int i) => switch (i) {
    0 => HomeTab(onOpenChat: () => _select(_chatIndex)),
    1 => const ServicesScreen(),
    2 => const ChatScreen(),
    3 => const OrdersScreen(),
    _ => const MoreScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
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
            : AppBottomNav(index: _index, onChanged: _select),
      ),
    );
  }
}
