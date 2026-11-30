import 'package:flutter/material.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/service_data.dart';

/// Lets the customer confirm or change their governorate.
/// When [current] is null the sheet can't be dismissed without a choice.
Future<String?> showGovernorateSheet(
  BuildContext context, {
  String? current,
  String? suggested,
}) {
  final mustChoose = current == null;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    isDismissible: !mustChoose,
    enableDrag: !mustChoose,
    builder: (ctx) => PopScope(
      canPop: !mustChoose,
      child: _GovernorateSheet(current: current, suggested: suggested),
    ),
  );
}

class _GovernorateSheet extends StatelessWidget {
  const _GovernorateSheet({this.current, this.suggested});
  final String? current;
  final String? suggested;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                'Choose your governorate',
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'We only recommend workers who serve your area.',
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: colors.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ),
            if (suggested != null)
              ListTile(
                leading: Icon(Icons.my_location, color: colors.primary),
                title: Text('Use my location: $suggested',
                    style: const TextStyle(
                        fontFamily: fontFamily, fontWeight: FontWeight.bold)),
                onTap: () => Navigator.pop(context, suggested),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final area in serviceAreas)
                    ListTile(
                      title: Text(area,
                          style: const TextStyle(fontFamily: fontFamily)),
                      trailing: area == current
                          ? Icon(Icons.check_circle, color: colors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, area),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
