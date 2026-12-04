import 'dart:convert';
import 'dart:math';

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
///
/// Each entry has its own key, so the UI and background isolates can write at
/// the same time without one overwriting the other's entry.
class PatchLog {
  PatchLog({SharedPreferencesAsync? preferences, Random? random})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _random = random ?? Random();

  static const _prefix = 'patch_log.';
  static const _maxEntries = 50;

  final SharedPreferencesAsync _preferences;
  final Random _random;

  /// All entries, newest first.
  Future<List<PatchLogEntry>> read() async {
    return [
      for (final value in (await _all()).reversed)
        PatchLogEntry.fromJson(jsonDecode(value) as Map<String, dynamic>),
    ];
  }

  /// Adds [entry], dropping the oldest entries past [_maxEntries].
  Future<void> add(PatchLogEntry entry) async {
    // Microseconds since epoch, zero-padded so keys sort by time, plus a
    // random suffix so two writes in the same microsecond don't collide.
    final micros = DateTime.now().microsecondsSinceEpoch.toString().padLeft(
      20,
      '0',
    );
    final key = '$_prefix$micros.${_random.nextInt(1 << 32)}';
    await _preferences.setString(key, jsonEncode(entry.toJson()));

    final keys = await _keys();
    if (keys.length <= _maxEntries) return;
    for (final old in keys.take(keys.length - _maxEntries)) {
      await _preferences.remove(old);
    }
  }

  /// Removes every entry.
  Future<void> clear() async {
    for (final key in await _keys()) {
      await _preferences.remove(key);
    }
  }

  /// Every entry's key, oldest first: keys sort by write time.
  Future<List<String>> _keys() async {
    return (await _preferences.getKeys())
        .where((key) => key.startsWith(_prefix))
        .toList()
      ..sort();
  }

  /// Every entry's JSON, oldest first.
  Future<List<String>> _all() async {
    return [
      for (final key in await _keys()) ?await _preferences.getString(key),
    ];
  }
}
