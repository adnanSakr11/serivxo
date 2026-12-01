import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:servixo/features/assistant/presentation/widgets/governorate_sheet.dart';
import '../cubits/home_cubit.dart';

Future<void> pickGovernorate(BuildContext context) async {
  final cubit = context.read<HomeCubit>();
  final s = cubit.state;
  final picked = await showGovernorateSheet(
    context,
    current: s.governorate,
    suggested: s.suggestedGovernorate,
  );
  if (picked != null) cubit.setGovernorate(picked);
}