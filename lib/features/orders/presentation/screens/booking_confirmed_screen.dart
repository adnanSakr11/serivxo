import 'package:flutter/material.dart';
import 'package:servixo/core/const/app_const.dart';
import 'package:servixo/features/auth/presentation/widgets/auth_button.dart';
import 'package:servixo/features/home/presentation/screens/home_screen.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key, required this.workerName});
  final String workerName;

  // HomeScreen is the first route; go back to it, optionally on a given tab.
  void _backHome(BuildContext context, {int? tab}) {
    if (tab != null) homeTabRequest.value = tab;
    Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 96, color: Colors.green),
                const SizedBox(height: 20),
                Text(
                  'Request sent!',
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$workerName will review your request. You can follow its status in your Orders.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: fontFamily,
                    fontSize: 16,
                    color: colors.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 32),
                AuthButton(
                  text: 'View my orders',
                  backgroundColor: colors.primary,
                  textColor: colors.surface,
                  onTap: () => _backHome(context, tab: 3),
                ),
                TextButton(
                  onPressed: () => _backHome(context),
                  child: Text(
                    'Back to home',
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