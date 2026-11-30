import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/features/Emergency/presentation/screens/emergency_screen.dart';
import 'package:servixo/features/Finishing/presentation/screens/finishing_screen.dart';
import 'package:servixo/features/Tool%20Rental/presentation/screens/tool_rental_screen.dart';
import 'package:servixo/features/assistant/presentation/screens/chat_screen.dart';
import 'package:servixo/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:servixo/features/auth/presentation/screens/login_screen.dart';
import 'package:servixo/features/home/presentation/widgets/worker_home_card.dart';
import 'package:servixo/features/maintenance/presentation/screens/maintenance_screen.dart';
import 'package:servixo/shared/presentation/widgets/app_search_bar.dart';
import 'package:servixo/shared/presentation/widgets/features_container.dart';

import '../../domain/entities/worker_entities.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  static const String id = 'HomeId';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = FirebaseAuth.instance.currentUser;
        final photoUrl = user?.photoURL;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Image.asset(appLogo, height: 40, width: 40),
                const Text('Servixo'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: colors.primary,
                  backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                      ? NetworkImage(photoUrl)
                      : null,
                  child: photoUrl == null || photoUrl.isEmpty
                      ? Icon(Icons.person, color: colors.onSurface)
                      : null,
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
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSearchBar(
                      fillColor: Colors.grey[200],
                      hintText: 'Search for a service, professional, or tool..',
                      prefixIcon: Icon(Icons.search_outlined),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'What needs fixing today?',
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, ChatScreen.id),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: colors.surface.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: colors.primary.withOpacity(0.3),
                              blurRadius: 3,
                              offset: Offset(-3, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Image.asset(aiChatPic),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ask Servixo AI',
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Describe your issue and get instatr suggestions',
                                    style: TextStyle(
                                      fontFamily: fontFamily,
                                      fontSize: 14,
                                      color: colors.onSurface.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.primary,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 18,
                                  color: colors.surface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          FeaturesContainer(
                            backgroundColor: Color(0xff74BCFF),
                            child: Image.asset(
                              maintenance,
                              height: 45,
                              width: 45,
                            ),
                            label: 'maintenance',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MaintenanceScreen(),
                              ),
                            ),
                          ),
                          FeaturesContainer(
                            backgroundColor: Color(0xffF4CAB6),
                            child: Image.asset(
                              siren,
                              height: 45,
                              width: 45,
                              color: Color(0xff892B00),
                            ),
                            label: 'Emergency',

                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EmergencyScreen(),
                              ),
                            ),
                          ),
                          FeaturesContainer(
                            backgroundColor: Color(0xffE4D6F7),
                            child: Image.asset(
                              paintbrush,
                              height: 45,
                              width: 45,
                              color: Color(0xff8A38F5),
                            ),
                            label: 'Finishing',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FinishingScreen(),
                              ),
                            ),
                          ),
                          FeaturesContainer(
                            backgroundColor: Color(0xffD6E9D8),
                            child: Image.asset(
                              screwDriver,
                              height: 45,
                              width: 45,
                              color: Color(0xff074F00),
                            ),
                            label: 'Tool Rental',
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ToolRentalScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    _WorkersList(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WorkersList extends StatelessWidget {
  const _WorkersList();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('workers')
          .limit(20)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Could not load professionals')),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No professionals available yet')),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: docs.length,
          itemBuilder: (_, i) => workerHomeCard(
            worker: Worker.fromMap(docs[i].id, docs[i].data()),
          ),
        );
      },
    );
  }
}
