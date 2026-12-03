import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_text_field.dart';
import '../cubit/edit_profile_cubit.dart';

/// Used by customers (Account settings) and workers (Professional Profile).
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<EditProfileCubit>()..init(),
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
  final _aboutCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _pickSource(BuildContext context) {
    final cubit = context.read<EditProfileCubit>();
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
                cubit.pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                cubit.pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<EditProfileCubit>().save(
          name: _nameCtrl.text,
          about: _aboutCtrl.text,
        );
  }

  Widget _label(String t, ColorScheme c) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 6, top: 16),
        child: Text(
          t,
          style: TextStyle(
            color: c.onSurface,
            fontFamily: fontFamily,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

  Widget _thumb(Widget image, VoidCallback onRemove) => Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 90, height: 90, child: image),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: GestureDetector(
              onTap: onRemove,
              child: const CircleAvatar(
                radius: 11,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return MultiBlocListener(
      listeners: [
        // Fill the fields once, when the saved data arrives.
        BlocListener<EditProfileCubit, EditProfileState>(
          listenWhen: (p, c) => p.loading && !c.loading,
          listener: (_, state) {
            _nameCtrl.text = state.initialName;
            _aboutCtrl.text = state.initialAbout;
          },
        ),
        BlocListener<EditProfileCubit, EditProfileState>(
          listener: (context, state) {
            if (state.completed) {
              _snack('Profile updated', color: Colors.green.shade700);
              Navigator.pop(context, true);
            } else if (state.error != null) {
              _snack(state.error!);
            }
          },
        ),
      ],
      child: BlocBuilder<EditProfileCubit, EditProfileState>(
        builder: (context, state) {
          final cubit = context.read<EditProfileCubit>();

          if (state.loading) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Edit profile',
                    style: TextStyle(fontFamily: fontFamily)),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          final ImageProvider? avatar = state.newPhoto != null
              ? MemoryImage(state.newPhoto!)
              : (state.photoUrl != null ? NetworkImage(state.photoUrl!) : null);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Edit profile',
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
                      const SizedBox(height: 16),
                      Center(
                        child: GestureDetector(
                          onTap: state.busy ? null : () => _pickSource(context),
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 60,
                                backgroundColor:
                                    colors.primary.withValues(alpha: 0.1),
                                backgroundImage: avatar,
                                child: avatar == null
                                    ? Icon(Icons.person_outline,
                                        size: 60, color: colors.primary)
                                    : null,
                              ),
                              Positioned(
                                right: 0,
                                bottom: 2,
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: colors.primary,
                                  child: const Icon(Icons.camera_alt_outlined,
                                      size: 18, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _label('Name', colors),
                      AppTextFormField(
                        controller: _nameCtrl,
                        hintText: 'Your name',
                        maxLines: 1,
                        prefixIcon:
                            Icon(Icons.person_outline, color: colors.onSurface),
                        validator: (v) => (v == null || v.trim().length < 2)
                            ? 'Enter your name'
                            : null,
                      ),
                      if (state.isWorker) ...[
                        _label('About you', colors),
                        AppTextFormField(
                          controller: _aboutCtrl,
                          hintText: 'Tell customers about your work',
                          maxLines: 4,
                          validator: (v) => (v == null || v.trim().length < 10)
                              ? 'Write at least 10 characters'
                              : null,
                        ),
                        _label(
                          'Previous work (${state.portfolioCount}/${EditProfileCubit.maxPortfolio})',
                          colors,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < state.portfolio.length; i++)
                              _thumb(
                                Image.network(
                                  state.portfolio[i],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.broken_image_outlined,
                                    color: colors.primary,
                                  ),
                                ),
                                () => cubit.removeSavedPortfolio(i),
                              ),
                            for (var i = 0; i < state.newPortfolio.length; i++)
                              _thumb(
                                Image.memory(state.newPortfolio[i],
                                    fit: BoxFit.cover),
                                () => cubit.removeNewPortfolio(i),
                              ),
                            if (state.portfolioCount <
                                EditProfileCubit.maxPortfolio)
                              GestureDetector(
                                onTap: state.busy ? null : cubit.addPortfolio,
                                child: Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color:
                                          colors.primary.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 28),
                      AuthButton(
                        text: 'Save changes',
                        isLoading: state.busy,
                        backgroundColor: colors.primary,
                        textColor: colors.surface,
                        onTap: _save,
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}