import 'package:material_ui/material_ui.dart';

import '../themes/dimensions.dart';
import 'widgets.dart';

class ErrorIndicator extends StatelessWidget {
  const ErrorIndicator({
    super.key,
    required this.title,
    required this.label,
    required this.onPressed,
  });

  final String title;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppDimensions.paddingLarge,
        children: [
          const CustomIcon(iconPath: CustomIcons.bug),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          OutlinedButton(onPressed: onPressed, child: Text(label)),
        ],
      ),
    );
  }
}
