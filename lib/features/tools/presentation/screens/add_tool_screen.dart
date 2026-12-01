import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_text_field.dart';
import '../cubit/add_tool_cubit.dart';

class AddToolScreen extends StatelessWidget {
  const AddToolScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<AddToolCubit>(),
        child: const _View(),
      );
}

class _View extends StatefulWidget {
  const _View();
  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _pickSource(BuildContext context) {
    final cubit = context.read<AddToolCubit>();
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                cubit.pick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                cubit.pick(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AddToolCubit>().submit(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          price: double.parse(_priceCtrl.text.trim()),
          quantity: int.parse(_qtyCtrl.text.trim()),
        );
  }

  Widget _label(String t, ColorScheme c) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 6, top: 14),
        child: Text(t,
            style: TextStyle(
              color: c.onSurface,
              fontFamily: fontFamily,
              fontWeight: FontWeight.bold,
            )),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<AddToolCubit, AddToolState>(
      listener: (context, state) {
        if (state.completed) {
          Navigator.pop(context, true);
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
          title: const Text('Add a tool',
              style: TextStyle(fontFamily: fontFamily)),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: GestureDetector(
                      onTap: state.busy ? null : () => _pickSource(context),
                      child: Container(
                        width: 180,
                        height: 150,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          image: state.bytes == null
                              ? null
                              : DecorationImage(
                                  image: MemoryImage(state.bytes!),
                                  fit: BoxFit.cover,
                                ),
                        ),
                        child: state.bytes == null
                            ? Icon(Icons.add_a_photo_outlined,
                                size: 40, color: colors.primary)
                            : null,
                      ),
                    ),
                  ),
                  _label('Tool name', colors),
                  AppTextFormField(
                    controller: _nameCtrl,
                    hintText: 'e.g. Electric drill',
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Enter the tool name'
                        : null,
                  ),
                  _label('Description', colors),
                  AppTextFormField(
                    controller: _descCtrl,
                    hintText: 'Condition, power, what it is good for',
                    maxLines: 3,
                    validator: (v) => (v == null || v.trim().length < 5)
                        ? 'Write a short description'
                        : null,
                  ),
                  _label('Price per day (EGP)', colors),
                  AppTextFormField(
                    controller: _priceCtrl,
                    hintText: 'e.g. 50',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      return (n == null || n <= 0) ? 'Enter a valid price' : null;
                    },
                  ),
                  _label('Units available for rent', colors),
                  AppTextFormField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return (n == null || n < 1 || n > 999)
                          ? 'Enter a valid number'
                          : null;
                    },
                  ),
                  const SizedBox(height: 28),
                  AuthButton(
                    text: 'Publish',
                    isLoading: state.busy,
                    backgroundColor: colors.primary,
                    textColor: colors.surface,
                    onTap: _submit,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}