import 'dart:async';
import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../../data/database/database.dart';
import '../../data/managers/session/session_manager.dart';
import '../../data/repositories/profile/profile_repository.dart';
import '../../data/repositories/settings/settings_repository.dart';
import '../../domain/models/app_settings.dart';
import '../../l10n/generated/app_localizations.dart';

import '../../utils/utils.dart';

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({
    required this._profileRepository,
    required this._settingsRepository,
    required this._sessionManager,
  }) {
    load = Command0(_load);
    updateTheme = Command1(_updateTheme);
    updateLanguage = Command1(_updateLanguage);
    updateDurationFormat = Command1(_updateDurationFormat);
    removeProfile = Command1(_removeProfile);
    switchProfile = Command1(_switchProfile);

    _settingsRepository.addListener(notifyListeners);
    _sessionManager.addListener(notifyListeners);
    _profilesSubscription = _profileRepository.watchProfiles().listen((
      profiles,
    ) {
      _profiles = profiles;
      notifyListeners();
    });

    unawaited(load.execute());
  }

  final ProfileRepository _profileRepository;
  final SettingsRepository _settingsRepository;
  final SessionManager _sessionManager;
  late final StreamSubscription<List<Profile>> _profilesSubscription;

  List<Profile> _profiles = [];

  late Command0<void> load;
  late Command1<void, ThemeMode> updateTheme;
  late Command1<void, String> updateLanguage;
  late Command1<void, String> updateDurationFormat;
  late Command1<void, Profile> removeProfile;
  late Command1<void, Profile> switchProfile;

  AppSettings get appSettings => _settingsRepository.appSettings;
  ThemeMode get themeMode => appSettings.themeMode;
  String get language => appSettings.languageCode;
  String get durationFormat => appSettings.durationFormat;
  Profile get activeProfile => _profiles.firstWhere(
    (profile) => profile.id == _sessionManager.profileId,
  );
  List<Profile> get profiles => UnmodifiableListView(_profiles);
  List<Locale> get availableLocales => AppLocalizations.supportedLocales;
  List<ThemeMode> get availableThemes => ThemeMode.values;
  List<String> get availableDurationFormats => AppDurationFormat.values;
  String get versionString => _settingsRepository.versionString;

  Future<Result<void>> _load() async {
    try {
      return await _settingsRepository.load();
    } finally {
      notifyListeners();
    }
  }

  Future<Result<void>> _updateTheme(ThemeMode theme) {
    return _settingsRepository.updateTheme(themeMode: theme);
  }

  Future<Result<void>> _updateLanguage(String languageCode) {
    return _settingsRepository.updateLanguage(languageCode: languageCode);
  }

  Future<Result<void>> _updateDurationFormat(String durationFormat) {
    return _settingsRepository.updateDurationFormat(
      durationFormat: durationFormat,
    );
  }

  Future<Result<void>> _switchProfile(Profile profile) {
    return _sessionManager.initializeSession(profileId: profile.id);
  }

  Future<Result<void>> _removeProfile(Profile profile) async {
    try {
      final isActiveProfile = activeProfile.id == profile.id;
      final remainingProfiles = _profiles
          .where((existingProfile) => existingProfile.id != profile.id)
          .toList();
      final removeResult = await _profileRepository.removeProfile(
        profileId: profile.id,
      );
      if (removeResult is Ok<void> &&
          isActiveProfile &&
          remainingProfiles.isNotEmpty) {
        return await _sessionManager.initializeSession(
          profileId: remainingProfiles.first.id,
        );
      }
      return removeResult;
    } finally {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _settingsRepository.removeListener(notifyListeners);
    _sessionManager.removeListener(notifyListeners);
    unawaited(_profilesSubscription.cancel());
    load.dispose();
    updateTheme.dispose();
    updateLanguage.dispose();
    updateDurationFormat.dispose();
    removeProfile.dispose();
    switchProfile.dispose();
    super.dispose();
  }
}
