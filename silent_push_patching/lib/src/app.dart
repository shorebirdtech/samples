import 'package:material_ui/material_ui.dart';

import 'boarding_pass/boarding_pass_page.dart';
import 'flights/trips.dart';
import 'profile/profile_page.dart';
import 'theme.dart';
import 'trips/trips_page.dart';
import 'updates/update_controller.dart';

class PloverApp extends StatelessWidget {
  const PloverApp({super.key, required this.trips, required this.updates});

  final Trips trips;
  final UpdateController updates;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Plover Air',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: _Shell(trips: trips, updates: updates),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.trips, required this.updates});

  final Trips trips;
  final UpdateController updates;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          TripsPage(
            trips: widget.trips,
            onOpenBoardingPass: () => setState(() => _tab = 1),
          ),
          BoardingPassPage(booking: widget.trips.next),
          ProfilePage(updates: widget.updates),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage),
            label: 'Trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2),
            label: 'Boarding pass',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
