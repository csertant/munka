import '../../../utils/utils.dart';
import '../../database/database.dart';

abstract class TimeEntriesRepository {
  Future<Result<TimeEntry?>> getActiveEntry({required Id profileId});
  Future<Result<List<TimeEntry>>> getRecentEntries({required Id profileId});
  Future<Result<List<TimeEntry>>> getAllEntries({required Id profileId});
  Future<Result<TimeEntry>> getTimeEntryById({required Id timeEntryId});

  Stream<TimeEntry?> watchActiveEntry({required Id profileId});
  Stream<List<TimeEntry>> watchRecentEntries({required Id profileId});
  Stream<List<TimeEntry>> watchAllEntries({required Id profileId});

  Future<Result<void>> startTimer({required Id profileId});
  Future<Result<void>> stopTimer({required TimeEntry entry});

  Future<Result<void>> saveEntry({
    required Id profileId,
    String? project,
    String? notes,
    required DateTime startedAt,
    DateTime? endedAt,
  });
  Future<Result<void>> modifyEntry({required TimeEntry entry});
  Future<Result<void>> removeEntry({required Id entryId});

  Future<Result<void>> clearTemporaryCsvFiles();
  Future<Result<void>> exportTimeEntriesToCsv({
    required List<TimeEntry> timeEntries,
  });
}
