import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'patch_log.dart';
import 'update_controller.dart';

/// Profile → App updates: what the app runs, and every patch check with what
/// triggered it, including the ones that ran while the app was closed.
class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key, required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final entries = controller.entries;
        return Scaffold(
          appBar: AppBar(
            title: const Text('App updates'),
            actions: [
              IconButton(
                tooltip: 'Check for an update now',
                onPressed: controller.checking
                    ? null
                    : () => controller.check(PatchTrigger.appLaunch),
                icon: const Icon(Icons.refresh),
              ),
              IconButton(
                tooltip: 'Clear history',
                onPressed: entries.isEmpty ? null : controller.clear,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: controller.reload,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _StatusCard(controller: controller),
                const SizedBox(height: 24),
                Text(
                  'History',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                if (entries.isEmpty)
                  const Text('Nothing yet.')
                else
                  Card(
                    child: Column(
                      children: [
                        for (final entry in entries) _LogTile(entry: entry),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.controller});

  final UpdateController controller;

  @override
  Widget build(BuildContext context) {
    final patches = controller.patches;
    final unknown = controller.updaterAvailable ? '…' : 'unavailable';
    final waiting = patches != null && patches.next != patches.running;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Row('Version', controller.version ?? '…'),
            _Row(
              'Running',
              patches == null ? unknown : patchName(patches.running),
            ),
            _Row(
              'Next start',
              patches == null ? unknown : patchName(patches.next),
            ),
            _Row('Update pushes', controller.pushStatus ?? '…'),
            if (controller.checking) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            if (waiting) ...[
              const SizedBox(height: 12),
              Text(
                '${patchName(patches.next)} is downloaded and runs the next '
                'time the app starts.',
                style: const TextStyle(color: Brand.coral),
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.blueGrey)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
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
      leading: Icon(icon, color: Brand.navy),
      title: Text(
        entry.trigger.label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        '${_formatTime(entry.time)} · running ${patchName(entry.runningPatch)}'
        '\n${entry.result}',
      ),
      isThreeLine: true,
    );
  }
}

/// `patch 3`, or `no patch` for the release as shipped.
String patchName(int? patch) => patch == null ? 'no patch' : 'patch $patch';

String _formatTime(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)} '
      '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
}
