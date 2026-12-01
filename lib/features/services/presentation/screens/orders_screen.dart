// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:servixo/core/const/app_const.dart';
// import 'package:servixo/core/di/injection.dart';

// class OrdersScreen extends StatelessWidget {
//   const OrdersScreen({super.key});

//   @override
//   Widget build(BuildContext context) => BlocProvider(
//         create: (_) => sl<OrdersCubit>()..watch(asWorker: false),
//         child: const _OrdersView(),
//       );
// }

// class _OrdersView extends StatelessWidget {
//   const _OrdersView();

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Orders', style: TextStyle(fontFamily: fontFamily)),
//       ),
//       body: BlocBuilder<OrdersCubit, OrdersState>(
//         builder: (context, state) {
//           if (state.loading) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (state.error != null && state.orders.isEmpty) {
//             return Center(
//               child: Text(state.error!,
//                   style: const TextStyle(fontFamily: fontFamily)),
//             );
//           }
//           if (state.orders.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.receipt_long_outlined,
//                       size: 72, color: colors.primary.withValues(alpha: 0.5)),
//                   const SizedBox(height: 12),
//                   Text(
//                     'No orders yet',
//                     style: TextStyle(
//                       fontFamily: fontFamily,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: colors.onSurface,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     'Your requests and bookings will show up here.',
//                     style: TextStyle(
//                       fontFamily: fontFamily,
//                       color: colors.onSurface.withValues(alpha: 0.7),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }
//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: state.orders.length,
//             itemBuilder: (_, i) => OrderCard(order: state.orders[i]),
//           );
//         },
//       ),
//     );
//   }
// }