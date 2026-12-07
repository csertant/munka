import 'package:material_ui/material_ui.dart';

import '../themes/dimensions.dart';

class CustomHeader extends StatelessWidget {
  const CustomHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  static const BorderRadius defaultBorderRadius = BorderRadius.vertical(
    top: Radius.circular(AppDimensions.borderRadiusMedium),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        Text(subtitle, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
