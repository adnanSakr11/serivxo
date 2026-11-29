import 'package:flutter/material.dart';
import '../../../../core/const/app_const.dart';
import '../../domain/entities/app_user.dart';

const countryCodes = ['+20', '+966', '+971', '+965', '+962', '+974'];

class RoleToggle extends StatelessWidget {
  const RoleToggle({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  final UserRole selected;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoleChip(
            label: 'Customer',
            icon: Icons.person_outline,
            active: selected == UserRole.customer,
            onTap: () => onChanged(UserRole.customer),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _RoleChip(
            label: 'Service Provider',
            icon: Icons.work_outline,
            active: selected == UserRole.provider,
            onTap: () => onChanged(UserRole.provider),
          ),
        ),
      ],
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fg = active ? Colors.white : colors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          color: active ? colors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CountryCodePicker extends StatelessWidget {
  const CountryCodePicker({
    super.key,
    required this.value,
    required this.color,
    required this.onChanged,
  });
  final String value;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 12),
        Icon(Icons.phone_outlined, color: color),
        const SizedBox(width: 6),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isDense: true,
            icon: Icon(Icons.keyboard_arrow_down, color: color),
            style: TextStyle(color: color, fontFamily: fontFamily),
            items: countryCodes
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (c) {
              if (c != null) onChanged(c);
            },
          ),
        ),
        Container(
          width: 1,
          height: 24,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          color: color.withValues(alpha: 0.3),
        ),
      ],
    );
  }
}
