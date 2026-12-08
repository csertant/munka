import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

import '../../utils/utils.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

class AppLanguage {
  static const String hu = 'hu';
  static const String en = 'en';
}

class AppDurationFormat {
  static const String decimal = 'decimal';
  static const String hoursMinutes = 'hours_minutes';

  static const List<String> values = [decimal, hoursMinutes];
}

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default(AppLanguage.hu) String languageCode,
    @Default(AppDurationFormat.decimal) String durationFormat,
    @Default(ThemeMode.system) ThemeMode themeMode,
  }) = _AppSettings;

  factory AppSettings.fromJson(Json json) => _$AppSettingsFromJson(json);
}
