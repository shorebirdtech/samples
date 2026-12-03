// Sends a data-only FCM message that tells every install to download the
// latest Shorebird patch in the background.
//
// Run it after `shorebird patch android`:
//
//   dart run tool/send_patch_push.dart
//
// Auth, one of:
//   * a service-account key at tool/service-account.json (gitignored), or a
//     path given with --service-account or GOOGLE_APPLICATION_CREDENTIALS;
//   * an OAuth access token with --access-token, e.g. from
//     `gcloud auth print-access-token`.
//
// Options:
//   --project <id>   Firebase project id. Defaults to the key's project, then
//                    to shorebird-silent-push-demo.
//   --topic <name>   Defaults to shorebird-patches.
//   --dry-run        Print the request body without sending it.
import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

// Must match patchTopic and patchMessageType in
// lib/src/updates/patch_push.dart. They are repeated here because that file
// imports Flutter, which `dart run` can't load.
const _defaultTopic = 'shorebird-patches';
const _messageType = 'shorebird_patch';
const _defaultProject = 'shorebird-silent-push-demo';
const _defaultKeyPath = 'tool/service-account.json';
const _scope = 'https://www.googleapis.com/auth/firebase.messaging';

Future<void> main(List<String> arguments) async {
  final options = _parse(arguments);
  final topic = options['topic'] ?? _defaultTopic;

  final body = jsonEncode({
    'message': {
      'topic': topic,
      // No `notification` block: the message is data-only, so nothing is
      // shown and the app's background handler runs instead.
      'data': {
        'type': _messageType,
        'sent_at': DateTime.now().toUtc().toIso8601String(),
      },
      'android': {
        // High priority wakes the device from Doze. FCM may lower the
        // priority of apps whose high-priority messages never show a
        // notification, so keep these to one per published patch.
        'priority': 'HIGH',
        // Give up if the device stays offline for a day; the app checks on
        // launch anyway.
        'ttl': '86400s',
      },
    },
  });

  if (options.containsKey('dry-run')) {
    stdout.writeln(
      const JsonEncoder.withIndent('  ').convert(jsonDecode(body)),
    );
    return;
  }

  final (client, keyProject) = await _authenticate(options);
  final project = options['project'] ?? keyProject ?? _defaultProject;
  try {
    final response = await client.post(
      Uri.https('fcm.googleapis.com', '/v1/projects/$project/messages:send'),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );
    if (response.statusCode != 200) {
      stderr.writeln('FCM returned ${response.statusCode}:\n${response.body}');
      exitCode = 1;
      return;
    }
    final name = (jsonDecode(response.body) as Map<String, dynamic>)['name'];
    stdout.writeln('Sent to topic "$topic" in $project: $name');
  } finally {
    client.close();
  }
}

/// Returns an authenticated client and, for a service-account key, the
/// project the key belongs to.
Future<(http.Client, String?)> _authenticate(
  Map<String, String> options,
) async {
  final token = options['access-token'];
  if (token != null) return (_BearerClient(token), null);

  final path =
      options['service-account'] ??
      Platform.environment['GOOGLE_APPLICATION_CREDENTIALS'] ??
      _defaultKeyPath;
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln(
      'No service-account key at $path.\n'
      'Download one from the Firebase console (Project settings > '
      'Service accounts > Generate new private key) and save it there, '
      'or pass --access-token.',
    );
    exit(64);
  }
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final client = await clientViaServiceAccount(
    ServiceAccountCredentials.fromJson(json),
    const [_scope],
  );
  return (client as http.Client, json['project_id'] as String?);
}

/// Parses `--name value` pairs and bare `--flag`s.
Map<String, String> _parse(List<String> arguments) {
  const valued = {'project', 'topic', 'service-account', 'access-token'};
  const flags = {'dry-run'};
  final options = <String, String>{};
  for (var i = 0; i < arguments.length; i++) {
    final name = arguments[i].replaceFirst(RegExp('^--'), '');
    if (flags.contains(name)) {
      options[name] = '';
    } else if (valued.contains(name) && i + 1 < arguments.length) {
      options[name] = arguments[++i];
    } else {
      stderr.writeln('Unknown or incomplete option: ${arguments[i]}');
      exit(64);
    }
  }
  return options;
}

class _BearerClient extends http.BaseClient {
  _BearerClient(this._token);

  final String _token;
  final _inner = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
