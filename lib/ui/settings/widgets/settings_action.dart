import 'package:material_ui/material_ui.dart';

import '../../core/themes/dimensions.dart';
import '../../core/widgets/widgets.dart';

class SettingsAction extends StatelessWidget {
  const SettingsAction({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconPath,
    required this.actionTitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String iconPath;
  final String actionTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingMedium,
        0,
        AppDimensions.paddingMedium,
        AppDimensions.paddingMedium,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: theme.colorScheme.outline),
                right: BorderSide(color: theme.colorScheme.outline),
                top: BorderSide(color: theme.colorScheme.outline),
              ),
              borderRadius: CustomHeader.defaultBorderRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              child: CustomHeader(title: title, subtitle: subtitle),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: CustomActionButton.defaultBorderRadius,
            ),
            child: CustomActionButton(
              title: actionTitle,
              iconPath: iconPath,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}
