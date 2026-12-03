import 'package:material_ui/material_ui.dart';

import '../flights/trips.dart';
import '../theme.dart';
import '../updates/update_controller.dart';
import '../updates/updates_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.updates});

  final UpdateController updates;

  @override
  Widget build(BuildContext context) {
    const passenger = Trips.passenger;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFFB08D57), Color(0xFFE2C68E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      child: Text(
                        passenger.name.split(' ').map((part) => part[0]).join(),
                        style: const TextStyle(
                          color: Brand.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            passenger.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Plover Club ${passenger.loyaltyTier}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Stat('Miles', _thousands(passenger.miles)),
                    _Stat('Member no.', passenger.loyaltyNumber),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                _Tile(
                  icon: Icons.notifications_none,
                  title: 'Notifications',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.payment_outlined,
                  title: 'Payment methods',
                  onTap: () {},
                ),
                _Tile(
                  icon: Icons.badge_outlined,
                  title: 'Travel documents',
                  onTap: () {},
                ),
                _Tile(icon: Icons.help_outline, title: 'Help', onTap: () {}),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListenableBuilder(
              listenable: updates,
              builder: (context, _) => _Tile(
                icon: Icons.system_update_outlined,
                title: 'App updates',
                subtitle: _versionLabel(updates),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => UpdatesPage(controller: updates),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String? _versionLabel(UpdateController updates) {
    final version = updates.version;
    if (version == null) return null;
    final patch = updates.patches?.running;
    return patch == null
        ? 'Version $version'
        : 'Version $version · patch $patch';
  }

  static String _thousands(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Brand.navy),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
