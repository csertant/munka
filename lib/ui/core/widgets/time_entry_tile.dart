import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database/database.dart';
import '../../../domain/models/models.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../../utils/utils.dart';
import '../themes/dimensions.dart';

class TimeEntryTile extends StatelessWidget {
  const TimeEntryTile({
    super.key,
    required this.timeEntry,
    this.durationFormat = AppDurationFormat.decimal,
  });

  final TimeEntry timeEntry;
  final String durationFormat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    final formattedDuration = (durationFormat == AppDurationFormat.decimal)
        ? AppDateUtils.formatDurationDecimal(
            timeEntry.startedAt,
            timeEntry.endedAt!,
          )
        : AppDateUtils.formatDurationHoursMinutes(
            timeEntry.startedAt,
            timeEntry.endedAt!,
          );
    ;
    final formattedStartEnd = [
      AppDateFormat.yMMddHHmm.format(timeEntry.startedAt),
      AppDateFormat.ddHHmm.format(timeEntry.endedAt!),
    ].join(' - ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.paddingMedium,
        AppDimensions.paddingMedium,
        AppDimensions.paddingMedium,
        0,
      ),
      child: ListTile(
        isThreeLine: true,
        onTap: () =>
            context.go(Routes.controlEntriesEdit(timeEntry.id.toString())),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
        ),
        title: Text(
          timeEntry.project ?? localizations.controlProjectEmptyPlaceholder,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              timeEntry.notes ?? localizations.controlNotesEmptyPlaceholder,
              style: theme.textTheme.bodyMedium,
            ),
            Text(formattedStartEnd, style: theme.textTheme.bodyMedium),
          ],
        ),
        trailing: Text(
          formattedDuration,
          style: theme.textTheme.titleMedium!.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
