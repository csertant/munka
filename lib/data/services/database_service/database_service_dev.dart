import '../../../utils/utils.dart';
import '../../database/database.dart';
import 'database_service.dart';

final Profile defaultProfile = Profile(
  id: 1,
  name: 'Default Profile',
  description: 'This is the default profile.',
  isDefault: true,
  createdAt: DateTime.now().subtract(const Duration(days: 1)),
  updatedAt: DateTime.now(),
);
final Profile otherProfile = Profile(
  id: 2,
  name: 'Other Profile',
  isDefault: false,
  createdAt: DateTime.now().subtract(const Duration(days: 2)),
  updatedAt: DateTime.now(),
);
final TimeEntry exampleActiveEntry = TimeEntry(
  id: 1,
  profileId: 1,
  project: 'Example Project A',
  notes: 'Example Notes',
  startedAt: DateTime.now().subtract(const Duration(minutes: 5)),
);
final List<TimeEntry> exampleRecentEntries = [
  TimeEntry(
    id: 2,
    profileId: 1,
    project: 'Example Project A',
    notes: 'Example Notes 2',
    startedAt: DateTime.now().subtract(const Duration(minutes: 20)),
    endedAt: DateTime.now().subtract(const Duration(minutes: 15)),
  ),
  TimeEntry(
    id: 3,
    profileId: 1,
    project: 'Example Project B',
    notes: 'Example Notes 3',
    startedAt: DateTime.now().subtract(const Duration(minutes: 65)),
    endedAt: DateTime.now().subtract(const Duration(minutes: 60)),
  ),
  TimeEntry(
    id: 4,
    profileId: 1,
    project: 'Example Project C',
    notes: 'Example Notes 4',
    startedAt: DateTime.now().subtract(const Duration(minutes: 120)),
    endedAt: DateTime.now().subtract(const Duration(minutes: 110)),
  ),
  TimeEntry(
    id: 5,
    profileId: 1,
    project: 'Example Project D',
    notes: 'Example Notes 5',
    startedAt: DateTime.now().subtract(const Duration(days: 1, minutes: 30)),
    endedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
];

class DatabaseServiceDev implements DatabaseService {
  @override
  Future<Result<Session>> getSession() async {
    return const Result.ok(Session(id: 1, profileId: 1));
  }

  @override
  Future<Result<void>> saveSession({required SessionsCompanion session}) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> removeSession() async {
    return const Result.ok(null);
  }

  @override
  Future<Result<List<Profile>>> getProfiles() async {
    return Result.ok([defaultProfile, otherProfile]);
  }

  @override
  Future<Result<Profile>> getProfileById({required Id profileId}) async {
    if (profileId == defaultProfile.id) {
      return Result.ok(defaultProfile);
    } else if (profileId == otherProfile.id) {
      return Result.ok(otherProfile);
    } else {
      return Result.error(NotFoundError('Profile not found.'));
    }
  }

  @override
  Future<Result<Profile>> getDefaultProfile() async {
    return Result.ok(defaultProfile);
  }

  @override
  Future<Result<void>> saveProfile({required ProfilesCompanion profile}) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> removeProfile({required Id profileId}) async {
    return const Result.ok(null);
  }

  @override
  Stream<List<Profile>> watchProfiles() {
    return Stream.value([defaultProfile, otherProfile]);
  }

  // ---- TimeEntry management ----

  @override
  Stream<TimeEntry?> watchActiveEntry({required Id profileId}) {
    return Stream.value(
      exampleActiveEntry.profileId == profileId ? exampleActiveEntry : null,
    );
  }

  @override
  Stream<List<TimeEntry>> watchRecentEntries({required Id profileId}) {
    return Stream.value(
      exampleRecentEntries
          .where((entry) => entry.profileId == profileId)
          .take(3)
          .toList(),
    );
  }

  @override
  Stream<List<TimeEntry>> watchAllEntries({required Id profileId}) {
    return Stream.value(
      exampleRecentEntries
          .where((entry) => entry.profileId == profileId)
          .toList(),
    );
  }

  @override
  Future<Result<TimeEntry?>> getActiveEntry({required Id profileId}) async {
    if (exampleActiveEntry.profileId == profileId) {
      return Result.ok(exampleActiveEntry);
    } else {
      return const Result.ok(null);
    }
  }

  @override
  Future<Result<List<TimeEntry>>> getRecentEntries({
    required Id profileId,
  }) async {
    final entries = exampleRecentEntries
        .where((entry) => entry.profileId == profileId)
        .take(3)
        .toList();
    return Result.ok(entries);
  }

  @override
  Future<Result<List<TimeEntry>>> getAllEntries({required Id profileId}) async {
    final entries = exampleRecentEntries
        .where((entry) => entry.profileId == profileId)
        .toList();
    return Result.ok(entries);
  }

  @override
  Future<Result<TimeEntry>> getTimeEntryById({required Id timeEntryId}) async {
    try {
      final entry = exampleRecentEntries.firstWhere(
        (entry) => entry.id == timeEntryId,
      );
      return Result.ok(entry);
    } on Exception catch (_) {
      return Result.error(NotFoundError('Time entry not found.'));
    }
  }

  @override
  Future<Result<void>> saveEntry({required TimeEntriesCompanion entry}) async {
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> removeEntry({required Id timeEntryId}) async {
    return const Result.ok(null);
  }
}
