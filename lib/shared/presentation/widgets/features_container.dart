import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';

class FeaturesContainer extends StatelessWidget {
  final Color backgroundColor;
  final Widget child;
  final String label;
  final void Function()? onTap;
  const FeaturesContainer({
    super.key,
    required this.backgroundColor,
    required this.child,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(10),
            margin: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: colors.primary.withOpacity(0.8),
                width: 2,
              ),
              color: backgroundColor,
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 3,
                  offset: Offset(-3, 6),
                ),
              ],
            ),
            child: child,
          ),
        ),

        Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: fontFamily,
              fontSize: 12,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
