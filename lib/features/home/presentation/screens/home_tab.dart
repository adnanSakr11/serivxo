// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:servixo/core/const/app_const.dart';
// import 'package:servixo/core/di/injection.dart';
// import 'package:servixo/features/Emergency/presentation/screens/emergency_screen.dart';
// import 'package:servixo/features/Finishing/presentation/screens/finishing_screen.dart';
// import 'package:servixo/features/tools/presentation/screens/tool_rental_screen.dart';
// import 'package:servixo/features/assistant/presentation/widgets/chat_worker_card.dart';
// import 'package:servixo/features/home/presentation/cubits/home_cubit.dart';
// import 'package:servixo/features/home/presentation/screens/account_settings_screen.dart';
// import 'package:servixo/features/home/presentation/widgets/pick_governorate.dart';
// import 'package:servixo/features/maintenance/presentation/screens/maintenance_screen.dart';
// import 'package:servixo/shared/presentation/widgets/app_search_bar.dart';
// import 'package:servixo/shared/presentation/widgets/features_container.dart';

// class HomeTab extends StatelessWidget {
//   const HomeTab({super.key, required this.onOpenChat});
//   final VoidCallback onOpenChat;

//   void _open(BuildContext context, Widget page) =>
//       Navigator.push(context, MaterialPageRoute(builder: (_) => page));

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final photoUrl = sl<FirebaseAuth>().currentUser?.photoURL;

//     return MultiBlocListener(
//       listeners: [
//         // First time in: no governorate saved yet, so ask for it.
//         BlocListener<HomeCubit, HomeState>(
//           listenWhen: (p, c) => !p.ready && c.ready && c.governorate == null,
//           listener: (context, _) => pickGovernorate(context),
//         ),
//         BlocListener<HomeCubit, HomeState>(
//           listenWhen: (p, c) => c.error != null && p.error != c.error,
//           listener: (context, state) {
//             ScaffoldMessenger.of(context)
//               ..hideCurrentSnackBar()
//               ..showSnackBar(
//                 SnackBar(
//                   content: Text(state.error!),
//                   backgroundColor: Colors.red,
//                   behavior: SnackBarBehavior.floating,
//                 ),
//               );
//           },
//         ),
//       ],
//       child: BlocBuilder<HomeCubit, HomeState>(
//         builder: (context, state) {
//           return Scaffold(
//             appBar: AppBar(
//               toolbarHeight: 64,
//               titleSpacing: 16,
//               title: Row(
//                 children: [
//                   Image.asset(appLogo, height: 40, width: 40),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Servixo',
//                           style: TextStyle(
//                             fontFamily: fontFamily,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 20,
//                             color: colors.onSurface,
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: state.ready
//                               ? () => pickGovernorate(context)
//                               : null,
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(Icons.location_on_outlined,
//                                   size: 14, color: colors.primary),
//                               const SizedBox(width: 2),
//                               Flexible(
//                                 child: Text(
//                                   state.governorate ?? 'Choose area',
//                                   overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(
//                                     fontFamily: fontFamily,
//                                     fontSize: 12,
//                                     color: colors.onSurface
//                                         .withValues(alpha: 0.8),
//                                   ),
//                                 ),
//                               ),
//                               Icon(Icons.keyboard_arrow_down_rounded,
//                                   size: 16, color: colors.onSurface),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               actions: [
//                 Padding(
//                   padding: const EdgeInsets.only(right: 14),
//                   child: GestureDetector(
//                     onTap: () => openAccountSettings(context),
//                     child: CircleAvatar(
//                       radius: 22,
//                       backgroundColor: colors.primary,
//                       backgroundImage: photoUrl != null && photoUrl.isNotEmpty
//                           ? NetworkImage(photoUrl)
//                           : null,
//                       child: photoUrl == null || photoUrl.isEmpty
//                           ? Icon(Icons.person, color: colors.surface)
//                           : null,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             body: RefreshIndicator(
//               onRefresh: () => context.read<HomeCubit>().load(silent: true),
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.fromLTRB(10, 16, 10, 20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     AppSearchBar(
//                       fillColor: Colors.grey[200],
//                       hintText: 'Search for a service, professional, or tool..',
//                       prefixIcon: const Icon(Icons.search_outlined),
//                     ),
//                     Center(
//                       child: Padding(
//                         padding: const EdgeInsets.all(8),
//                         child: Text(
//                           'What needs fixing today?',
//                           style: TextStyle(
//                             fontFamily: fontFamily,
//                             fontSize: 28,
//                             fontWeight: FontWeight.bold,
//                             color: colors.onSurface,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     _AiCard(onTap: onOpenChat),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 10,
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           FeaturesContainer(
//                             backgroundColor: const Color(0xff74BCFF),
//                             label: 'Maintenance',
//                             onTap: () =>
//                                 _open(context, const MaintenanceScreen()),
//                             child:
//                                 Image.asset(maintenance, height: 45, width: 45),
//                           ),
//                           FeaturesContainer(
//                             backgroundColor: const Color(0xffF4CAB6),
//                             label: 'Emergency',
//                             onTap: () =>
//                                 _open(context, const EmergencyScreen()),
//                             child: Image.asset(siren,
//                                 height: 45,
//                                 width: 45,
//                                 color: const Color(0xff892B00)),
//                           ),
//                           FeaturesContainer(
//                             backgroundColor: const Color(0xffE4D6F7),
//                             label: 'Finishing',
//                             onTap: () =>
//                                 _open(context, const FinishingScreen()),
//                             child: Image.asset(paintbrush,
//                                 height: 45,
//                                 width: 45,
//                                 color: const Color(0xff8A38F5)),
//                           ),
//                           FeaturesContainer(
//                             backgroundColor: const Color(0xffD6E9D8),
//                             label: 'Tool Rental',
//                             onTap: () =>
//                                 _open(context, const ToolRentalScreen()),
//                             child: Image.asset(screwDriver,
//                                 height: 45,
//                                 width: 45,
//                                 color: const Color(0xff074F00)),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     _WorkersSection(state: state),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// class _AiCard extends StatelessWidget {
//   const _AiCard({required this.onTap});
//   final VoidCallback onTap;

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(18),
//         decoration: BoxDecoration(
//           color: colors.surface.withValues(alpha: 0.85),
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//               color: colors.primary.withValues(alpha: 0.3),
//               blurRadius: 3,
//               offset: const Offset(-3, 6),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Image.asset(aiChatPic, height: 56, width: 56),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Ask Servixo AI',
//                     style: TextStyle(
//                       fontFamily: fontFamily,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: colors.onSurface,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Describe your issue and get instant suggestions',
//                     style: TextStyle(
//                       fontFamily: fontFamily,
//                       fontSize: 14,
//                       color: colors.onSurface.withValues(alpha: 0.9),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Container(
//               padding: const EdgeInsets.all(10),
//               decoration:
//                   BoxDecoration(shape: BoxShape.circle, color: colors.primary),
//               child: Icon(Icons.arrow_forward_ios_rounded,
//                   size: 18, color: colors.surface),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _WorkersSection extends StatelessWidget {
//   const _WorkersSection({required this.state});
//   final HomeState state;

//   String get _heading {
//     final r = state.result;
//     final g = state.governorate ?? 'your area';
//     if (r == null) return 'Professionals in $g';
//     if (r.radiusKm == 10) return 'Professionals near you';
//     if (r.radiusKm != null) return 'Professionals within ${r.radiusKm} km';
//     return 'Professionals in $g';
//   }

//   Widget _hint(String text) => Padding(
//         padding: const EdgeInsets.all(24),
//         child: Center(
//           child: Text(
//             text,
//             textAlign: TextAlign.center,
//             style: const TextStyle(fontFamily: fontFamily),
//           ),
//         ),
//       );

//   Widget _body(BuildContext context) {
//     final g = state.governorate;
//     if (g == null) {
//       return _hint('Choose your governorate to see professionals near you.');
//     }
//     if (state.loadingWorkers) {
//       return const Padding(
//         padding: EdgeInsets.all(24),
//         child: Center(child: CircularProgressIndicator()),
//       );
//     }
//     if (state.workersFailed) {
//       return Column(
//         children: [
//           _hint('Could not load professionals.'),
//           TextButton(
//             onPressed: () => context.read<HomeCubit>().load(),
//             child: const Text('Try again'),
//           ),
//         ],
//       );
//     }
//     final r = state.result;
//     if (r == null) return const SizedBox.shrink();
//     if (r.isEmpty) return _hint('No professionals in $g yet.');
//     return Column(
//       children: [for (final m in r.matches) ChatWorkerCard(match: m)],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(left: 8, bottom: 10),
//           child: Text(
//             _heading,
//             style: TextStyle(
//               fontFamily: fontFamily,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: colors.onSurface,
//             ),
//           ),
//         ),
//         _body(context),
//       ],
//     );
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/Emergency/presentation/screens/emergency_screen.dart';
import 'package:servixo/features/Finishing/presentation/screens/finishing_screen.dart';
import 'package:servixo/features/assistant/presentation/widgets/chat_worker_card.dart';
import 'package:servixo/features/home/presentation/cubits/home_cubit.dart';
import 'package:servixo/features/home/presentation/screens/account_settings_screen.dart';
import 'package:servixo/features/home/presentation/widgets/home_search_results.dart';
import 'package:servixo/features/home/presentation/widgets/pick_governorate.dart';
import 'package:servixo/features/maintenance/presentation/screens/maintenance_screen.dart';
import 'package:servixo/features/tools/data/tools_repository.dart';
import 'package:servixo/features/tools/domain/entities/tool_item.dart';
import 'package:servixo/shared/presentation/widgets/app_search_bar.dart';
import 'package:servixo/shared/presentation/widgets/features_container.dart';

import '../../../tools/presentation/screens/tool_rental_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onOpenChat});
  final VoidCallback onOpenChat;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _query = '';
  Future<List<ToolItem>>? _tools;

  // Tools are loaded the first time the user searches, then reused.
  Future<List<ToolItem>> get _toolsFuture => _tools ??= sl<ToolsRepository>()
      .fetchAvailable()
      .catchError((_) => <ToolItem>[]);

  void _open(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final photoUrl = sl<FirebaseAuth>().currentUser?.photoURL;

    return MultiBlocListener(
      listeners: [
        // First time in: no governorate saved yet, so ask for it.
        BlocListener<HomeCubit, HomeState>(
          listenWhen: (p, c) => !p.ready && c.ready && c.governorate == null,
          listener: (context, _) => pickGovernorate(context),
        ),
        BlocListener<HomeCubit, HomeState>(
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
        ),
      ],
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 64,
              titleSpacing: 16,
              title: Row(
                children: [
                  Image.asset(appLogo, height: 40, width: 40),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Servixo',
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: colors.onSurface,
                          ),
                        ),
                        GestureDetector(
                          onTap: state.ready
                              ? () => pickGovernorate(context)
                              : null,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 14, color: colors.primary),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  state.governorate ?? 'Choose area',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: fontFamily,
                                    fontSize: 12,
                                    color: colors.onSurface
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                              Icon(Icons.keyboard_arrow_down_rounded,
                                  size: 16, color: colors.onSurface),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: GestureDetector(
                    onTap: () => openAccountSettings(context),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: colors.primary,
                      backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl == null || photoUrl.isEmpty
                          ? Icon(Icons.person, color: colors.surface)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () => context.read<HomeCubit>().load(silent: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSearchBar(
                      fillColor: Colors.grey[200],
                      hintText: 'Search for a service, professional, or tool..',
                      prefixIcon: const Icon(Icons.search_outlined),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                    if (_query.isNotEmpty)
                      HomeSearchResults(
                        query: _query,
                        state: state,
                        toolsFuture: _toolsFuture,
                      )
                    else ...[
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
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
                      _AiCard(onTap: widget.onOpenChat),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FeaturesContainer(
                              backgroundColor: const Color(0xff74BCFF),
                              label: 'Maintenance',
                              onTap: () =>
                                  _open(context, const MaintenanceScreen()),
                              child: Image.asset(maintenance,
                                  height: 45, width: 45),
                            ),
                            FeaturesContainer(
                              backgroundColor: const Color(0xffF4CAB6),
                              label: 'Emergency',
                              onTap: () =>
                                  _open(context, const EmergencyScreen()),
                              child: Image.asset(siren,
                                  height: 45,
                                  width: 45,
                                  color: const Color(0xff892B00)),
                            ),
                            FeaturesContainer(
                              backgroundColor: const Color(0xffE4D6F7),
                              label: 'Finishing',
                              onTap: () =>
                                  _open(context, const FinishingScreen()),
                              child: Image.asset(paintbrush,
                                  height: 45,
                                  width: 45,
                                  color: const Color(0xff8A38F5)),
                            ),
                            FeaturesContainer(
                              backgroundColor: const Color(0xffD6E9D8),
                              label: 'Tool Rental',
                              onTap: () =>
                                  _open(context, const ToolRentalScreen()),
                              child: Image.asset(screwDriver,
                                  height: 45,
                                  width: 45,
                                  color: const Color(0xff074F00)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _WorkersSection(state: state),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AiCard extends StatelessWidget {
  const _AiCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.3),
              blurRadius: 3,
              offset: const Offset(-3, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Image.asset(aiChatPic, height: 56, width: 56),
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
                    'Describe your issue and get instant suggestions',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 14,
                      color: colors.onSurface.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: colors.primary),
              child: Icon(Icons.arrow_forward_ios_rounded,
                  size: 18, color: colors.surface),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkersSection extends StatelessWidget {
  const _WorkersSection({required this.state});
  final HomeState state;

  String get _heading {
    final r = state.result;
    final g = state.governorate ?? 'your area';
    if (r == null) return 'Professionals in $g';
    if (r.radiusKm == 10) return 'Professionals near you';
    if (r.radiusKm != null) return 'Professionals within ${r.radiusKm} km';
    return 'Professionals in $g';
  }

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: fontFamily),
          ),
        ),
      );

  Widget _body(BuildContext context) {
    final g = state.governorate;
    if (g == null) {
      return _hint('Choose your governorate to see professionals near you.');
    }
    if (state.loadingWorkers) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.workersFailed) {
      return Column(
        children: [
          _hint('Could not load professionals.'),
          TextButton(
            onPressed: () => context.read<HomeCubit>().load(),
            child: const Text('Try again'),
          ),
        ],
      );
    }
    final r = state.result;
    if (r == null) return const SizedBox.shrink();
    if (r.isEmpty) return _hint('No professionals in $g yet.');
    return Column(
      children: [for (final m in r.matches) ChatWorkerCard(match: m)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 10),
          child: Text(
            _heading,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
        ),
        _body(context),
      ],
    );
  }
}