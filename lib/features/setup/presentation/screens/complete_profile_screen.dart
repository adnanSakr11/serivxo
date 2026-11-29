import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/core/const/service_data.dart';
import 'package:servixo/core/di/injection.dart';
import 'package:servixo/core/navigation/post_auth_route.dart';
import 'package:servixo/features/auth/domain/entities/app_user.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:servixo/features/auth/presentation/widgets/signup_widgets.dart';

import '../cubits/complete_profile_cubit.dart';

class CompleteProfileScreen extends StatelessWidget {
  const CompleteProfileScreen({super.key});
  static const String id = 'complete_profile';

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<CompleteProfileCubit>()..init(),
        child: const _CompleteProfileView(),
      );
}

class _CompleteProfileView extends StatefulWidget {
  const _CompleteProfileView();
  @override
  State<_CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<_CompleteProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _yearsCtrl = TextEditingController();
  final _aboutCtrl = TextEditingController();
  String _code = countryCodes.first;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _yearsCtrl.dispose();
    _aboutCtrl.dispose();
    super.dispose();
  }

  String get _phone {
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'\D'), '');
    return '$_code${digits.replaceFirst(RegExp(r'^0+'), '')}';
  }

  void _submit(CompleteProfileState state) {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<CompleteProfileCubit>().submit(
          phone: state.hasBasics ? '' : _phone,
          about: _aboutCtrl.text.trim(),
          years: int.tryParse(_yearsCtrl.text.trim()) ?? 0,
        );
  }

  Widget _label(String t, ColorScheme c) => Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 4, top: 4),
        child: Text(t,
            style: TextStyle(
                color: c.onSurface,
                fontFamily: fontFamily,
                fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<CompleteProfileCubit, CompleteProfileState>(
      listener: (context, state) async {
        if (state.completed) {
          final route = await resolvePostVerifiedRoute();
          if (!context.mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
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
      builder: (context, state) {
        if (state.loading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final cubit = context.read<CompleteProfileCubit>();
        final isWorker = state.role == UserRole.provider;

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),
                    Text('Complete your profile',
                        style: TextStyle(
                          fontFamily: fontFamily,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: colors.onSurface,
                        )),
                    const SizedBox(height: 20),

                    if (!state.hasBasics) ...[
                      _label('I am a', colors),
                      RoleToggle(selected: state.role, onChanged: cubit.setRole),
                      const SizedBox(height: 14),
                      _label('Phone Number', colors),
                      AppTextFormField(
                        controller: _phoneCtrl,
                        hintText: 'Phone Number',
                        keyboardType: TextInputType.phone,
                        prefixIcon: CountryCodePicker(
                          value: _code,
                          color: colors.onSurface,
                          onChanged: (c) => setState(() => _code = c),
                        ),
                        validator: (v) {
                          final d = (v ?? '')
                              .replaceAll(RegExp(r'\D'), '')
                              .replaceFirst(RegExp(r'^0+'), '');
                          if (d.isEmpty) return 'Phone number is required';
                          if (d.length < 8 || d.length > 10) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ],

                    if (isWorker) ...[
                      const SizedBox(height: 14),
                      _label('Your craft', colors),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: crafts
                            .map((c) => ChoiceChip(
                                  label: Text(c),
                                  selected: state.craft == c,
                                  onSelected: (_) => cubit.setCraft(c),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      _label('Years of experience', colors),
                      AppTextFormField(
                        controller: _yearsCtrl,
                        hintText: 'e.g. 5',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null || n < 0 || n > 60) return 'Enter a valid number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      _label('About you', colors),
                      AppTextFormField(
                        controller: _aboutCtrl,
                        hintText: 'Tell customers about your work',
                        maxLines: 4,
                        validator: (v) => (v == null || v.trim().length < 10)
                            ? 'Write at least 10 characters'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _label('Areas you serve', colors),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: serviceAreas
                            .map((a) => FilterChip(
                                  label: Text(a),
                                  selected: state.areas.contains(a),
                                  onSelected: (_) => cubit.toggleArea(a),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 14),
                      _label('Previous work (portfolio)', colors),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < state.portfolio.length; i++)
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(state.portfolio[i],
                                      width: 90, height: 90, fit: BoxFit.cover),
                                ),
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: GestureDetector(
                                    onTap: () => cubit.removePortfolio(i),
                                    child: const CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Colors.black54,
                                      child: Icon(Icons.close,
                                          size: 14, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (state.portfolio.length < 8)
                            GestureDetector(
                              onTap: state.busy ? null : cubit.addPortfolio,
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: colors.primary.withValues(alpha: 0.5)),
                                ),
                                child: Icon(Icons.add_photo_alternate_outlined,
                                    color: colors.primary),
                              ),
                            ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 28),
                    AuthButton(
                      text: 'Continue',
                      isLoading: state.busy,
                      backgroundColor: colors.primary,
                      textColor: colors.surface,
                      onTap: () => _submit(state),
                    ),
                    const SizedBox(height: 30),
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