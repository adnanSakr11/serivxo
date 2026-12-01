import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/utils/date_format.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:servixo/features/orders/presentation/screens/booking_review_screen.dart';
import '../../../assistant/domain/entities/worker_summary.dart';
import '../../domain/entities/booking_order.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.worker});
  final WorkerSummary worker;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  DateTime? _date;
  String? _slot;
  bool _showErrors = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    setState(() => _showErrors = true);
    if (!_formKey.currentState!.validate() || _date == null || _slot == null) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingReviewScreen(
          worker: widget.worker,
          draft: BookingDraft(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            address: _addressCtrl.text.trim(),
            date: _date!,
            timeSlot: _slot!,
          ),
        ),
      ),
    );
  }

  Widget _label(String t, ColorScheme c) => Padding(
    padding: const EdgeInsets.only(left: 2, bottom: 6, top: 14),
    child: Text(
      t,
      style: TextStyle(
        color: c.onSurface,
        fontFamily: fontFamily,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    ),
  );

  Widget _error(String t) => Padding(
    padding: const EdgeInsets.only(left: 4, top: 6),
    child: Text(
      t,
      style: const TextStyle(color: Colors.red, fontFamily: fontFamily),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Book ${widget.worker.name}',
          style: const TextStyle(fontFamily: fontFamily),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Request name', colors),
                AppTextFormField(
                  controller: _titleCtrl,
                  hintText: 'Request Name',
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Enter a short name for your request'
                      : null,
                ),
                _label('Describe the problem', colors),
                AppTextFormField(
                  controller: _descCtrl,
                  hintText: 'What is wrong? Any details help the worker.',
                  maxLines: 4,
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Write at least 10 characters'
                      : null,
                ),
                _label('Address', colors),
                AppTextFormField(
                  controller: _addressCtrl,
                  hintText: 'Street, building, floor, apartment',
                  maxLines: 2,
                  prefixIcon: Icon(
                    Icons.location_on_outlined,
                    color: colors.onSurface,
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter your full address'
                      : null,
                ),
                _label('Preferred date', colors),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: _pickDate,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.onSurface.withValues(alpha: 0.4),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.event_outlined, color: colors.onSurface),
                        const SizedBox(width: 10),
                        Text(
                          _date == null ? 'Choose a date' : formatDate(_date!),
                          style: TextStyle(
                            fontFamily: fontFamily,
                            fontSize: 16,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showErrors && _date == null) _error('Choose a date'),
                _label('Preferred time', colors),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in kTimeSlots)
                      ChoiceChip(
                        label: Text(s),
                        selected: _slot == s,
                        onSelected: (_) => setState(() => _slot = s),
                      ),
                  ],
                ),
                if (_showErrors && _slot == null) _error('Choose a time slot'),
                const SizedBox(height: 28),
                AuthButton(
                  text: 'Continue',
                  backgroundColor: colors.primary,
                  textColor: colors.surface,
                  onTap: _continue,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
