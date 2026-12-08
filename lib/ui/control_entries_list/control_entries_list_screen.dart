import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/settings/settings_repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../core/widgets/widgets.dart';
import 'control_entries_list_viewmodel.dart';
import 'widgets/control_entries_list_header.dart';

class ControlEntriesListScreen extends StatefulWidget {
  const ControlEntriesListScreen({super.key, required this.viewModel});

  final ControlEntriesListViewModel viewModel;

  @override
  State<ControlEntriesListScreen> createState() =>
      _ControlEntriesListScreenState();
}

class _ControlEntriesListScreenState extends State<ControlEntriesListScreen> {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final appSettings = context.watch<SettingsRepository>().appSettings;
    return Scaffold(
      appBar: CustomAppBar.text(
        text: localizations.controlEntriesListScreenTitle,
        withBackButton: true,
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel.load,
        builder: (context, child) {
          if (widget.viewModel.load.completed) {
            return child!;
          } else if (widget.viewModel.load.running) {
            return const Center(child: CircularProgressIndicator());
          } else {
            return ErrorIndicator(
              title: localizations.controlEntriesListLoadErrorTitle,
              label: localizations.buttonLabelReload,
              onPressed: widget.viewModel.load.execute,
            );
          }
        },
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            return Column(
              children: [
                const ControlEntriesListHeader(),
                if (widget.viewModel.timeEntries.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(localizations.controlNoEntriesLabel),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.viewModel.timeEntries.length,
                      itemBuilder: (context, index) => TimeEntryTile(
                        timeEntry: widget.viewModel.timeEntries[index],
                        durationFormat: appSettings.durationFormat,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
