import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/const/service_groups.dart';
import 'package:servixo/core/utils/date_format.dart';
import 'package:servixo/features/assistant/presentation/widgets/message_bubble.dart'
    show textDirectionOf;
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/orders/domain/entities/booking_order.dart';

String _ago(DateTime? t) {
  if (t == null) return 'Just now';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'Just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  return '${d.inDays} d ago';
}

(String, Color) _statusOf(BookingOrder o, ColorScheme colors) {
  final emergency = o.timeSlot == kAsapSlot;
  switch (o.status) {
    case OrderStatus.pending:
      return emergency
          ? ('Emergency', Colors.red.shade700)
          : ('New', colors.primary);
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

/// A job request / appointment card of the worker app.
/// Accept & Decline show only when [onAccept] is given and the order is new.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.order,
    this.busy = false,
    this.onAccept,
    this.onReject,
  });

  final BookingOrder order;
  final bool busy;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (label, color) = _statusOf(order, colors);
    final showActions = onAccept != null && order.status == OrderStatus.pending;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.onSurface.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            order.title,
            textDirection: textDirectionOf(order.title),
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${order.customerName} · ${order.craft}',
            textDirection: textDirectionOf(order.customerName),
            style: TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: colors.primary,
            ),
          ),
          if (order.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              order.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: textDirectionOf(order.description),
              style: TextStyle(
                fontFamily: fontFamily,
                fontSize: 14,
                color: colors.onSurface.withValues(alpha: 0.8),
              ),
            ),
          ],
          const SizedBox(height: 10),
          _InfoRow(Icons.location_on_outlined, order.address),
          _InfoRow(
            Icons.event_outlined,
            '${formatDate(order.date)} · ${order.timeSlot}',
          ),
          const SizedBox(height: 8),
          Text(
            'Requested ${_ago(order.createdAt)}',
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              color: colors.onSurface.withValues(alpha: 0.6),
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
          Center(
            child: TextButton(
              onPressed: () => showJobDetails(context, order),
              child: Text(
                'View Details',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ),
          ),
          if (showActions) ...[
            AuthButton(
              text: 'Accept Request',
              isLoading: busy,
              backgroundColor: colors.primary,
              textColor: colors.surface,
              onTap: onAccept,
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: busy ? null : onReject,
              child: Text(
                'Decline',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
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
}

/// Full details of an order (used by "View Details" / "Appointment Details").
void showJobDetails(BuildContext context, BookingOrder o) {
  final colors = Theme.of(context).colorScheme;
  final (label, color) = _statusOf(o, colors);

  Widget row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 95,
              child: Text(
                k,
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            Expanded(
              child: SelectableText(
                v,
                textDirection: textDirectionOf(v),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      );

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              o.title,
              textDirection: textDirectionOf(o.title),
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            row('Customer', o.customerName),
            if (o.customerPhone.isNotEmpty) row('Phone', o.customerPhone),
            row('Service', o.craft),
            row('Address', o.address),
            row('Date', formatDate(o.date)),
            row('Time', o.timeSlot),
            if (o.description.isNotEmpty) row('Problem', o.description),
            if ((o.rejectionReason ?? '').isNotEmpty)
              row('Reason', o.rejectionReason!),
          ],
        ),
      ),
    ),
  );
}