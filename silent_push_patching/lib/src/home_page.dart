import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'build_info.dart';
import 'patch_downloader.dart';
import 'patch_log.dart';
import 'patch_push.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final _log = PatchLog();
  final _updater = ShorebirdUpdater();
  late final _downloader = PatchDownloader(updater: _updater, record: _log.add);

  List<PatchLogEntry> _entries = const [];
  _Patches? _patches;
  String? _version;
  String? _pushStatus;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
    unawaited(_check(PatchTrigger.appLaunch));
    unawaited(_listenForPushes());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The background handler may have written to the log while the app was
    // in the background.
    if (state == AppLifecycleState.resumed) unawaited(_reload());
    // The activity is going away but Android may keep the process. Let the
    // background handler end it after a download.
    if (state == AppLifecycleState.detached) markUiStopped();
  }

  Future<void> _listenForPushes() async {
    try {
      await listenForPatchMessages(
        (_) => unawaited(_check(PatchTrigger.pushInForeground)),
      );
      _setPushStatus('Subscribed to "$patchTopic"');
    } catch (error) {
      _setPushStatus('Could not subscribe to "$patchTopic": $error');
    }
  }

  void _setPushStatus(String status) {
    if (mounted) setState(() => _pushStatus = status);
  }

  Future<void> _check(PatchTrigger trigger) async {
    setState(() => _checking = true);
    await _downloader.run(trigger);
    if (!mounted) return;
    setState(() => _checking = false);
    await _reload();
  }

  Future<void> _reload() async {
    final entries = await _log.read();
    final patches = await _readPatches();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _patches = patches;
    });
  }

  /// What this process is running and what the next cold start will run,
  /// straight from the updater rather than from an older log entry.
  Future<_Patches?> _readPatches() async {
    if (!_updater.isAvailable) return null;
    try {
      return (
        running: (await _updater.readCurrentPatch())?.number,
        next: (await _updater.readNextPatch())?.number,
      );
    } on ReadPatchException {
      return null;
    }
  }

  Future<void> _clear() async {
    await _log.clear();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Silent Push Patching'),
        actions: [
          IconButton(
            tooltip: 'Check for a patch now',
            onPressed: _checking ? null : () => _check(PatchTrigger.appLaunch),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Clear the log',
            onPressed: _entries.isEmpty ? null : _clear,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _BuildBanner(),
            const SizedBox(height: 16),
            _StatusCard(
              version: _version,
              patches: _patches,
              updaterAvailable: _updater.isAvailable,
              checking: _checking,
              pushStatus: _pushStatus,
            ),
            const SizedBox(height: 24),
            Text('Patch log', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_entries.isEmpty)
              const Text('Nothing yet.')
            else
              for (final entry in _entries) _LogTile(entry: entry),
          ],
        ),
      ),
    );
  }
}

class _BuildBanner extends StatelessWidget {
  const _BuildBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: buildColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        buildLabel,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.version,
    required this.patches,
    required this.updaterAvailable,
    required this.checking,
    required this.pushStatus,
  });

  final String? version;
  final _Patches? patches;
  final bool updaterAvailable;
  final bool checking;
  final String? pushStatus;

  @override
  Widget build(BuildContext context) {
    final patches = this.patches;
    final unknown = updaterAvailable ? '…' : 'unavailable';
    final waiting = patches != null && patches.next != patches.running;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Row('Release', version ?? '…'),
            _Row(
              'Running',
              patches == null ? unknown : _patchName(patches.running),
            ),
            _Row(
              'Next cold start',
              patches == null ? unknown : _patchName(patches.next),
            ),
            _Row('Push', pushStatus ?? '…'),
            if (checking) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (waiting) ...[
              const SizedBox(height: 12),
              Text(
                '${_patchName(patches.next)} is downloaded. Close the app fully '
                '(swipe it away) and reopen it to run it.',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry});

  final PatchLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (entry.trigger) {
      PatchTrigger.appLaunch => Icons.touch_app_outlined,
      PatchTrigger.pushInBackground => Icons.notifications_paused_outlined,
      PatchTrigger.pushInForeground => Icons.notifications_active_outlined,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(entry.trigger.label),
      subtitle: Text(
        '${_formatTime(entry.time)} · running ${_patchName(entry.runningPatch)}'
        '\n${entry.result}',
      ),
      isThreeLine: true,
    );
  }
}

typedef _Patches = ({int? running, int? next});

String _patchName(int? patch) => patch == null ? 'no patch' : 'patch $patch';

String _formatTime(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}
