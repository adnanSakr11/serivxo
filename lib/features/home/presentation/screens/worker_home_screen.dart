import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';

class WorkerHomeScreen extends StatelessWidget {
  const WorkerHomeScreen({super.key});
  static const String id = 'WorkerHomeId';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servixo • Worker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthCubit>().signOut();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(
                  context, LoginScreen.id, (_) => false);
            },
          ),
        ],
      ),
      body: const Center(child: Text('Worker Home')),
    );
  }
}