import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import '../../../../core/utils/date_format.dart';
import '../../../assistant/presentation/widgets/message_bubble.dart'
    show textDirectionOf;
import '../../domain/entities/booking_order.dart';

/// One order, used by the customer's Orders tab and the worker's tabs.
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.forWorker = false,
    this.busy = false,
    this.onAccept,
    this.onReject,
    this.onCancel,
    this.onRate,
  });

  final BookingOrder order;
  final bool forWorker;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;
  final VoidCallback? onRate;

  (String, Color) get _status {
    switch (order.status) {
      case OrderStatus.pending:
        return (forWorker ? 'New request' : 'In progress', Colors.orange.shade800);
      case OrderStatus.accepted:
        return ('Accepted', Colors.green.shade700);
      case OrderStatus.rejected:
        return ('Rejected', Colors.red.shade700);
      case OrderStatus.completed:
        return ('Completed', Colors.blue.shade700);
      case OrderStatus.cancelled:
        return ('Cancelled', Colors.grey.shade700);
    }
  }

  Widget _row(BuildContext context, IconData icon, String text) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              textDirection: textDirectionOf(text),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 14,
                color: colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, color) = _status;
    final showActions = forWorker && order.status == OrderStatus.pending;
    final showCancel = !forWorker && order.canCancel && onCancel != null;
    final showRate = !forWorker && order.canRate && onRate != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.title,
                  textDirection: textDirectionOf(order.title),
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: colors.onSurface,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          if (forWorker) ...[
            _row(context, Icons.person_outline, order.customerName),
            if (order.customerPhone.isNotEmpty)
              _row(context, Icons.phone_outlined, order.customerPhone),
          ] else
            _row(context, Icons.handyman_outlined,
                '${order.workerName} • ${order.craft}'),
          _row(context, Icons.event_outlined, formatDate(order.date)),
          _row(context, Icons.schedule, order.timeSlot),
          _row(context, Icons.location_on_outlined, order.address),
          if (order.description.isNotEmpty)
            _row(context, Icons.notes_rounded, order.description),
          if (order.status == OrderStatus.completed && order.rating != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    'Your rating: ${order.rating!.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontFamily: fontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          if (order.status == OrderStatus.rejected &&
              (order.rejectionReason ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Reason: ${order.rejectionReason}',
                textDirection: textDirectionOf(order.rejectionReason!),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 14,
                  color: Colors.red.shade800,
                ),
              ),
            ),
          ],
          if (showRate) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: busy ? null : onRate,
                icon: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.star_rounded),
                label: const Text('Rate & complete'),
              ),
            ),
          ],
          if (showCancel) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: busy ? null : onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                child: const Text('Cancel request'),
              ),
            ),
          ],
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: busy ? null : onAccept,
                    child: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}