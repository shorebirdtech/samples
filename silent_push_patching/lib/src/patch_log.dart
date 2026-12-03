import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What started a patch check.
enum PatchTrigger {
  /// The app was opened by the user.
  appLaunch('App opened'),

  /// A data-only push arrived while the app was in the background or not
  /// running. Android started a Flutter engine without UI to handle it.
  pushInBackground('Push, app closed or in background'),

  /// A data-only push arrived while the app was on screen.
  pushInForeground('Push, app on screen');

  const PatchTrigger(this.label);

  /// A short description for the log.
  final String label;
}

/// One patch check, as shown in the on-screen log.
class PatchLogEntry {
  const PatchLogEntry({
    required this.time,
    required this.trigger,
    required this.result,
    required this.runningPatch,
    required this.nextPatch,
  });

  factory PatchLogEntry.fromJson(Map<String, dynamic> json) {
    return PatchLogEntry(
      time: DateTime.parse(json['time'] as String),
      trigger: PatchTrigger.values.byName(json['trigger'] as String),
      result: json['result'] as String,
      runningPatch: json['runningPatch'] as int?,
      nextPatch: json['nextPatch'] as int?,
    );
  }

  /// When the check finished.
  final DateTime time;

  /// What started the check.
  final PatchTrigger trigger;

  /// What happened, in words.
  final String result;

  /// The patch the process was running when the check finished, or null for
  /// the release with no patch.
  final int? runningPatch;

  /// The patch that the next cold start will run, or null for the release.
  final int? nextPatch;

  Map<String, dynamic> toJson() => {
    'time': time.toIso8601String(),
    'trigger': trigger.name,
    'result': result,
    'runningPatch': runningPatch,
    'nextPatch': nextPatch,
  };
}

/// Stores [PatchLogEntry]s on the device.
///
/// Uses [SharedPreferencesAsync], which has no in-memory cache, so entries
/// written by the background handler's isolate show up in the UI isolate the
/// next time it reads.
class PatchLog {
  PatchLog({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'patch_log';
  static const _maxEntries = 50;

  final SharedPreferencesAsync _preferences;

  /// All entries, newest first.
  Future<List<PatchLogEntry>> read() async {
    final raw = await _preferences.getStringList(_key) ?? const [];
    return [
      for (final item in raw.reversed)
        PatchLogEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
    ];
  }

  /// Adds [entry], dropping the oldest entries past [_maxEntries].
  Future<void> add(PatchLogEntry entry) async {
    final raw = await _preferences.getStringList(_key) ?? const [];
    final updated = [...raw, jsonEncode(entry.toJson())];
    final start = updated.length > _maxEntries
        ? updated.length - _maxEntries
        : 0;
    await _preferences.setStringList(_key, updated.sublist(start));
  }

  /// Removes every entry.
  Future<void> clear() => _preferences.remove(_key);
}
