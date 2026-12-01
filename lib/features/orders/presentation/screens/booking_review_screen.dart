import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/core/utils/date_format.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../../assistant/presentation/widgets/message_bubble.dart'
    show textDirectionOf;
import '../../domain/entities/booking_order.dart';
import '../cubits/booking_cubit.dart';
import 'booking_confirmed_screen.dart';

class BookingReviewScreen extends StatelessWidget {
  const BookingReviewScreen({
    super.key,
    required this.worker,
    required this.draft,
  });
  final WorkerSummary worker;
  final BookingDraft draft;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<BookingCubit>(),
        child: _ReviewView(worker: worker, draft: draft),
      );
}

class _ReviewView extends StatelessWidget {
  const _ReviewView({required this.worker, required this.draft});
  final WorkerSummary worker;
  final BookingDraft draft;

  Widget _row(String label, String value, ColorScheme colors) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 95,
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                textDirection: textDirectionOf(value),
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state.done) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BookingConfirmedScreen(workerName: worker.name),
            ),
          );
        } else if (state.error != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(state.error!),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Booking review',
              style: TextStyle(fontFamily: fontFamily)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    children: [
                      _row('Request', draft.title, colors),
                      _row('Worker', '${worker.name} • ${worker.craft}', colors),
                      _row('Address', draft.address, colors),
                      _row('Date', formatDate(draft.date), colors),
                      _row('Time', draft.timeSlot, colors),
                      _row('Description', draft.description, colors),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AuthButton(
                  text: 'Submit',
                  isLoading: state.busy,
                  backgroundColor: colors.primary,
                  textColor: colors.surface,
                  onTap: () => context
                      .read<BookingCubit>()
                      .submit(worker: worker, draft: draft),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: state.busy ? null : () => Navigator.pop(context),
                  child: Text(
                    'Edit booking',
                    style: TextStyle(
                      fontFamily: fontFamily,
                      fontSize: 16,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}