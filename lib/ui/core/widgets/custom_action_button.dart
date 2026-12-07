import 'package:material_ui/material_ui.dart';

import '../themes/dimensions.dart';
import 'widgets.dart';

class CustomActionButton extends StatelessWidget {
  const CustomActionButton({
    super.key,
    this.onTap,
    required this.title,
    required this.iconPath,
    this.borderRadius,
  });

  final VoidCallback? onTap;
  final String title;
  final String iconPath;
  final BorderRadius? borderRadius;

  static const BorderRadius defaultBorderRadius = BorderRadius.vertical(
    bottom: Radius.circular(AppDimensions.borderRadiusMedium),
  );

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius ?? CustomActionButton.defaultBorderRadius,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppDimensions.paddingMedium,
          children: [
            CustomIcon(iconPath: iconPath),
            Text(title),
          ],
        ),
      ),
    );
  }
}
