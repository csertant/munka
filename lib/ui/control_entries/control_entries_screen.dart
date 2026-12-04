import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../routing/routes.dart';
import '../core/themes/dimensions.dart';
import '../core/widgets/widgets.dart';
import 'control_entries_viewmodel.dart';

class ControlEntriesScreen extends StatefulWidget {
  const ControlEntriesScreen({super.key, required this.viewModel});

  final ControlEntriesViewModel viewModel;

  @override
  State<ControlEntriesScreen> createState() => _ControlEntriesScreenState();
}

class _ControlEntriesScreenState extends State<ControlEntriesScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    widget.viewModel.createTimeEntry.addListener(_onCreateTimeEntryResult);
    widget.viewModel.modifyTimeEntry.addListener(_onModifyTimeEntryResult);
    widget.viewModel.removeTimeEntry.addListener(_onRemoveTimeEntryResult);
  }

  @override
  void didUpdateWidget(covariant ControlEntriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.viewModel.createTimeEntry.removeListener(
      _onCreateTimeEntryResult,
    );
    widget.viewModel.createTimeEntry.addListener(_onCreateTimeEntryResult);
    oldWidget.viewModel.modifyTimeEntry.removeListener(
      _onModifyTimeEntryResult,
    );
    widget.viewModel.modifyTimeEntry.addListener(_onModifyTimeEntryResult);
    oldWidget.viewModel.removeTimeEntry.removeListener(
      _onRemoveTimeEntryResult,
    );
    widget.viewModel.removeTimeEntry.addListener(_onRemoveTimeEntryResult);
  }

  @override
  void dispose() {
    widget.viewModel.createTimeEntry.removeListener(_onCreateTimeEntryResult);
    widget.viewModel.modifyTimeEntry.removeListener(_onModifyTimeEntryResult);
    widget.viewModel.removeTimeEntry.removeListener(_onRemoveTimeEntryResult);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CustomAppBar.text(
        text: widget.viewModel.isEditing
            ? localizations.controlEntriesEditScreenTitle
            : localizations.controlEntriesNewScreenTitle,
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
              title: localizations.controlEntriesLoadErrorTitle,
              label: localizations.buttonLabelReload,
              onPressed: widget.viewModel.load.execute,
            );
          }
        },
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                child: Form(
                  key: _formKey,
                  child: Column(
                    spacing: AppDimensions.paddingSmall,
                    children: [
                      CustomTextField(
                        controller: widget.viewModel.projectController,
                        labelText: localizations.controlEntryProject,
                      ),
                      CustomTextField(
                        controller: widget.viewModel.notesController,
                        labelText: localizations.controlEntryNotes,
                      ),
                      CustomDateTimeField(
                        labelText: localizations.controlEntryStartedAt,
                        required: true,
                        initialValue: widget.viewModel.startedAt,
                        onChanged: widget.viewModel.setStartedAt,
                      ),
                      CustomDateTimeField(
                        labelText: localizations.controlEntryEndedAt,
                        required: true,
                        initialValue: widget.viewModel.endedAt,
                        onChanged: widget.viewModel.setEndedAt,
                      ),
                      const SizedBox(height: AppDimensions.paddingLarge),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: AppDimensions.paddingMedium,
                        children: [
                          CustomIconButton.normal(
                            iconPath: CustomIcons.delete,
                            tooltip: localizations.buttonLabelClear,
                            onTap: () async {
                              await widget.viewModel.removeTimeEntry.execute();
                              if (context.mounted) {
                                context.go(Routes.controlEntriesList);
                              }
                            },
                          ),
                          OutlinedButton(
                            onPressed: () => _onSaveButtonPressed(context),
                            child: Text(localizations.buttonLabelSave),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _onSaveButtonPressed(BuildContext context) async {
    final isEditing = widget.viewModel.isEditing;
    if (_formKey.currentState?.validate() ?? false) {
      if (isEditing) {
        await widget.viewModel.modifyTimeEntry.execute();
        if (context.mounted && widget.viewModel.modifyTimeEntry.completed) {
          Navigator.of(context).maybePop();
        }
      } else {
        await widget.viewModel.createTimeEntry.execute();
        if (context.mounted && widget.viewModel.createTimeEntry.completed) {
          Navigator.of(context).maybePop();
        }
      }
    }
  }

  void _onCreateTimeEntryResult() {
    final localizations = AppLocalizations.of(context)!;
    showFeedbackOnResult(
      context: context,
      action: widget.viewModel.createTimeEntry,
      successMessage: localizations.controlEntriesTimeEntryCreated,
      errorMessage: localizations.errorWhileCreatingTimeEntry,
    );
  }

  void _onModifyTimeEntryResult() {
    final localizations = AppLocalizations.of(context)!;
    showFeedbackOnResult(
      context: context,
      action: widget.viewModel.modifyTimeEntry,
      successMessage: localizations.controlEntriesTimeEntryModified,
      errorMessage: localizations.errorWhileModifyingTimeEntry,
    );
  }

  void _onRemoveTimeEntryResult() {
    final localizations = AppLocalizations.of(context)!;
    showFeedbackOnResult(
      context: context,
      action: widget.viewModel.removeTimeEntry,
      successMessage: localizations.controlEntriesTimeEntryRemoved,
      errorMessage: localizations.errorWhileRemovingTimeEntry,
    );
  }
}
