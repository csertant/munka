import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/database/database.dart';
import '../../data/managers/session/session_manager.dart';
import '../../data/repositories/timeentries/timeentries_repository.dart';
import '../../utils/utils.dart';

class ShareViewModel extends ChangeNotifier {
  ShareViewModel({
    required this._timeEntriesRepository,
    required this._sessionManager,
  }) {
    load = Command0(_load);
    exportTimeEntriesToCsv = Command0(_exportTimeEntriesToCsv);

    _sessionManager.addListener(_onSessionChanged);
    _timeEntriesSubscription = _timeEntriesRepository
        .watchAllEntries(profileId: _sessionManager.profileId!)
        .listen((entries) {
          _timeEntries = entries;
          notifyListeners();
        });

    _exportFrom = AppDateUtils.oneWeekAgo();
    _exportUntil = DateTime.now();

    unawaited(load.execute());
  }

  final TimeEntriesRepository _timeEntriesRepository;
  final SessionManager _sessionManager;
  late StreamSubscription<List<TimeEntry>> _timeEntriesSubscription;

  List<TimeEntry> _timeEntries = [];
  List<TimeEntry> _filteredTimeEntries = [];
  late DateTime _exportFrom;
  late DateTime _exportUntil;

  late Command0<void> load;
  late Command0<void> exportTimeEntriesToCsv;

  List<TimeEntry> get timeEntries => _timeEntries;
  int get filteredTimeEntriesCount => _filteredTimeEntries.length;
  DateTime? get exportFrom => _exportFrom;
  DateTime? get exportUntil => _exportUntil;

  Future<Result<void>> _load() async {
    try {
      final profileId = _sessionManager.profileId;
      if (profileId == null) {
        return Result.error(NotFoundError('No active session found'));
      }
      final timeEntriesResult = await _timeEntriesRepository.getAllEntries(
        profileId: _sessionManager.profileId!,
      );
      switch (timeEntriesResult) {
        case Ok<List<TimeEntry>>():
          _timeEntries = timeEntriesResult.value;
          _filterTimeEntries();
          return const Result.ok(null);
        case Error<List<TimeEntry>>():
          return Result.error(timeEntriesResult.error);
      }
    } finally {
      notifyListeners();
    }
  }

  Future<Result<void>> _exportTimeEntriesToCsv() async {
    try {
      if (_filteredTimeEntries.isEmpty) {
        return Result.error(
          NotFoundError('No time entries found for the selected date range.'),
        );
      }
      final exportResult = await _timeEntriesRepository.exportTimeEntriesToCsv(
        timeEntries: _filteredTimeEntries,
      );
      switch (exportResult) {
        case Ok<void>():
          return const Result.ok(null);
        case Error<void>():
          return Result.error(exportResult.error);
      }
    } finally {
      notifyListeners();
    }
  }

  void _filterTimeEntries() {
    _filteredTimeEntries = _timeEntries
        .where(
          (entry) =>
              entry.startedAt.isAfter(_exportFrom) &&
              entry.endedAt != null &&
              entry.endedAt!.isBefore(_exportUntil),
        )
        .toList();
  }

  void setExportFrom(DateTime? value) {
    if (value == null) {
      return;
    }
    _exportFrom = value;
    _filterTimeEntries();
    notifyListeners();
  }

  void setExportUntil(DateTime? value) {
    if (value == null) {
      return;
    }
    _exportUntil = value;
    _filterTimeEntries();
    notifyListeners();
  }

  Future<void> _onSessionChanged() async {
    await _timeEntriesSubscription.cancel();
    _timeEntriesSubscription = _timeEntriesRepository
        .watchAllEntries(profileId: _sessionManager.profileId!)
        .listen((entries) {
          _timeEntries = entries;
          notifyListeners();
        });
    await load.execute();
  }

  @override
  void dispose() {
    _sessionManager.removeListener(_onSessionChanged);
    unawaited(_timeEntriesSubscription.cancel());
    load.dispose();
    exportTimeEntriesToCsv.dispose();
    super.dispose();
  }
}
