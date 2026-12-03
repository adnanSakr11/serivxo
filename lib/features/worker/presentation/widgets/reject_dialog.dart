import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/features/orders/domain/entities/booking_order.dart';
import 'package:servixo/features/orders/presentation/cubits/orders_cubit.dart';

/// Asks the worker for a reason, then rejects the order.
/// Must be called under the OrdersCubit provider.
Future<void> rejectOrder(BuildContext context, BookingOrder order) async {
  final cubit = context.read<OrdersCubit>();
  final reason = await showDialog<String>(
    context: context,
    builder: (_) => const _RejectDialog(),
  );
  if (reason == null) return;
  cubit.reject(order.id, reason);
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
      title: const Text('Decline request'),
      content: TextField(
        controller: _ctrl,
        maxLines: 3,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Why are you declining this request?',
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
          child: const Text('Decline', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}