import 'package:flutter/material.dart';
import 'package:chargespot/application/services/app_store.dart';
import 'package:chargespot/core/theme/app_theme.dart';
import 'package:chargespot/data/models/models.dart';
import 'package:chargespot/presentation/role_selection_page.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key, required this.store});
  final AppStore store;

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DriverDashboard(
        store: widget.store,
        onFind: () => setState(() => index = 1),
      ),
      StationDiscovery(store: widget.store),
      ReservationsPage(store: widget.store),
      DriverHistoryPage(store: widget.store),
      DriverProfilePage(store: widget.store),
    ];
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final destinations = const [
      (Icons.grid_view_rounded, 'Home'),
      (Icons.map_outlined, 'Stations'),
      (Icons.calendar_month_outlined, 'Bookings'),
      (Icons.bolt_outlined, 'Sessions'),
      (Icons.person_outline_rounded, 'Profile'),
    ];
    return Scaffold(
      appBar: narrow
          ? AppBar(
              title: const Text('ChargeSpot'),
              actions: [_LogoutButton(store: widget.store)],
            )
          : null,
      drawer: narrow
          ? null
          : Drawer(
              width: 240,
              backgroundColor: Colors.white,
              child: SafeArea(
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(Icons.bolt_rounded, color: AppTheme.green),
                          SizedBox(width: 8),
                          Text(
                            'ChargeSpot',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                              color: AppTheme.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    for (int i = 0; i < destinations.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          selected: i == index,
                          selectedTileColor: AppTheme.green.withValues(
                            alpha: 0.10,
                          ),
                          leading: Icon(
                            destinations[i].$1,
                            color: i == index
                                ? AppTheme.green
                                : AppTheme.secondary,
                          ),
                          title: Text(
                            destinations[i].$2,
                            style: TextStyle(
                              fontWeight: i == index
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == index
                                  ? AppTheme.green
                                  : AppTheme.navy,
                            ),
                          ),
                          onTap: () => setState(() => index = i),
                        ),
                      ),
                    const Spacer(),
                    _LogoutButton(store: widget.store),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
      body: Row(
        children: [
          if (!narrow) const SizedBox.shrink(),
          Expanded(
            child: IndexedStack(index: index, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: narrow
          ? NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (v) => setState(() => index = v),
              destinations: [
                for (final d in destinations)
                  NavigationDestination(icon: Icon(d.$1), label: d.$2),
              ],
            )
          : null,
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () {
      store.logout();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => RoleSelectionPage(store: store)),
        (_) => false,
      );
    },
    icon: const Icon(Icons.logout_rounded),
    label: const Text('Sign out'),
  );
}

class DriverDashboard extends StatelessWidget {
  const DriverDashboard({super.key, required this.store, required this.onFind});
  final AppStore store;
  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    final upcoming = store.reservations
        .where((r) => r.status == ReservationStatus.upcoming)
        .toList();
    return PageScaffold(
      title: 'Good morning, ${store.driverName}',
      subtitle: 'Your next charge is closer than you think.',
      actions: [
        FilledButton.icon(
          onPressed: onFind,
          icon: const Icon(Icons.search_rounded),
          label: const Text('Find a Charging Station'),
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatCard(
              title: 'Total bookings',
              value: '${store.reservations.length}',
              icon: Icons.calendar_today_outlined,
            ),
            _StatCard(
              title: 'Completed sessions',
              value: '${store.sessions.length}',
              icon: Icons.bolt_rounded,
            ),
            _StatCard(
              title: 'Energy consumed',
              value:
                  '${store.sessions.fold<double>(0, (a, s) => a + s.energy).toStringAsFixed(1)} kWh',
              icon: Icons.eco_outlined,
            ),
          ],
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (_, c) {
            final wide = c.maxWidth > 900;
            final list = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nearby charging stations',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 12),
                for (final station in store.stations) ...[
                  StationCard(store: store, station: station),
                  const SizedBox(height: 12),
                ],
              ],
            );
            final side = Column(
              children: [
                if (upcoming.isNotEmpty)
                  _UpcomingCard(store: store, reservation: upcoming.first),
                const SizedBox(height: 12),
                _QuickSessionCard(store: store),
              ],
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: list),
                      const SizedBox(width: 18),
                      SizedBox(width: 300, child: side),
                    ],
                  )
                : Column(children: [list, const SizedBox(height: 12), side]);
          },
        ),
      ],
    );
  }
}

class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.children,
  });
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 12,
              spacing: 12,
              children: [
                SizedBox(
                  width: MediaQuery.sizeOf(context).width > 700
                      ? 520
                      : double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          subtitle!,
                          style: const TextStyle(color: AppTheme.secondary),
                        ),
                      ],
                    ],
                  ),
                ),
                for (final action in actions) action,
              ],
            ),
            const SizedBox(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });
  final String title, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.sizeOf(context).width < 600
        ? (MediaQuery.sizeOf(context).width - 60) / 2
        : 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.green),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: AppTheme.secondary),
            ),
          ],
        ),
      ),
    ),
  );
}

class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.store, required this.station});
  final AppStore store;
  final Station station;
  @override
  Widget build(BuildContext context) {
    final stationChargers = store.chargers
        .where((c) => c.stationId == station.id)
        .toList();
    final available = stationChargers
        .where((c) => c.status == ChargerStatus.available)
        .length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (_, c) {
            final narrow = c.maxWidth < 560;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        station.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                    ),
                    StatusBadge(
                      label: station.status,
                      status: station.status == 'Active',
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  station.address,
                  style: const TextStyle(color: AppTheme.secondary),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    Text(
                      '${station.distance} km',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '$available available',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.green,
                      ),
                    ),
                    Text(
                      '\$${station.price.toStringAsFixed(2)}/kWh',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            );
            final button = OutlinedButton(
              onPressed: () => showStationDetails(context, store, station),
              child: const Text('View Details'),
            );
            return narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      details,
                      const SizedBox(height: 12),
                      SizedBox(width: double.infinity, child: button),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: 12),
                      button,
                    ],
                  );
          },
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.status});
  final String label;
  final bool status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: (status ? AppTheme.green : const Color(0xFFEFAF25)).withValues(
        alpha: 0.12,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: status ? AppTheme.green : const Color(0xFFA66B00),
      ),
    ),
  );
}

class StationDiscovery extends StatefulWidget {
  const StationDiscovery({super.key, required this.store});
  final AppStore store;
  @override
  State<StationDiscovery> createState() => _StationDiscoveryState();
}

class _StationDiscoveryState extends State<StationDiscovery> {
  final search = TextEditingController();
  String connector = 'All';
  bool availableOnly = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var stations = widget.store.stations
        .where(
          (s) =>
              s.name.toLowerCase().contains(search.text.toLowerCase()) ||
              s.address.toLowerCase().contains(search.text.toLowerCase()),
        )
        .toList();
    if (availableOnly) {
      stations = stations
          .where(
            (s) => widget.store.chargers.any(
              (c) => c.stationId == s.id && c.status == ChargerStatus.available,
            ),
          )
          .toList();
    }
    if (connector != 'All') {
      stations = stations
          .where(
            (s) => widget.store.chargers.any(
              (c) => c.stationId == s.id && c.connector == connector,
            ),
          )
          .toList();
    }
    return PageScaffold(
      title: 'Find Charging Stations',
      subtitle: 'Explore stations near you',
      actions: [
        OutlinedButton.icon(
          onPressed: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Map view'),
              content: const SizedBox(
                width: 420,
                height: 260,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.map_outlined, size: 48, color: AppTheme.green),
                      SizedBox(height: 12),
                      Text(
                        'Google Maps is not configured. Demo station markers are unavailable in this view.',
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Map view'),
        ),
      ],
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    controller: search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Search location',
                    ),
                  ),
                ),
                DropdownButton<String>(
                  value: connector,
                  items: ['All', 'CCS', 'Type 2', 'CHAdeMO']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => setState(() => connector = v!),
                ),
                FilterChip(
                  label: const Text('Available only'),
                  selected: availableOnly,
                  onSelected: (v) => setState(() => availableOnly = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (stations.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Text(
                'No stations match these filters.',
                style: TextStyle(color: AppTheme.secondary),
              ),
            ),
          )
        else
          for (final station in stations) ...[
            StationCard(store: widget.store, station: station),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

void showStationDetails(BuildContext context, AppStore store, Station station) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => DraggableScrollableSheet(
      initialChildSize: 0.78,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, controller) => SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              station.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              station.address,
              style: const TextStyle(color: AppTheme.secondary),
            ),
            const SizedBox(height: 18),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3EF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Icon(
                  Icons.location_on_rounded,
                  size: 42,
                  color: AppTheme.green,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              station.description,
              style: const TextStyle(color: AppTheme.secondary),
            ),
            const SizedBox(height: 18),
            for (final charger in store.chargers.where(
              (c) => c.stationId == station.id,
            ))
              Card(
                child: ListTile(
                  title: Text(
                    charger.id,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${charger.connector} • ${charger.type} • \$${charger.price.toStringAsFixed(2)}/kWh',
                  ),
                  trailing: StatusBadge(
                    label: charger.status.name == 'outOfService'
                        ? 'Out of Service'
                        : charger.status.name[0].toUpperCase() +
                              charger.status.name.substring(1),
                    status: charger.status == ChargerStatus.available,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  showBookingFlow(context, store, station);
                },
                child: const Text('Book a Charging Slot'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void showBookingFlow(BuildContext context, AppStore store, Station station) {
  final chargers = store.chargers
      .where(
        (c) => c.stationId == station.id && c.status == ChargerStatus.available,
      )
      .toList();
  if (chargers.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No available chargers at this station.')),
    );
    return;
  }
  Charger charger = chargers.first;
  DateTime date = DateTime.now().add(const Duration(days: 1));
  String time = '09:00 AM';
  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Book a charging slot'),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<Charger>(
                initialValue: charger,
                decoration: const InputDecoration(labelText: 'Charger'),
                items: chargers
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text('${c.id} • ${c.connector}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setDialogState(() => charger = v!),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: dialogContext,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                    initialDate: date,
                  );
                  if (picked != null) setDialogState(() => date = picked);
                },
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('${date.day}/${date.month}/${date.year}'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: time,
                decoration: const InputDecoration(labelText: 'Time slot'),
                items:
                    ['09:00 AM', '10:30 AM', '12:00 PM', '2:30 PM', '5:00 PM']
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                onChanged: (v) => setDialogState(() => time = v!),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              try {
                final id = store.createReservation(
                  station.id,
                  charger.id,
                  date,
                  time,
                );
                Navigator.pop(dialogContext);
                showPaymentConfirmation(context, store, station, charger, id);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString().replaceAll('Exception: ', '')),
                  ),
                );
              }
            },
            child: const Text('Review & Pay'),
          ),
        ],
      ),
    ),
  );
}

void showPaymentConfirmation(
  BuildContext context,
  AppStore store,
  Station station,
  Charger charger,
  String reservationId,
) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Simulated payment'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${station.name} • ${charger.id}'),
          const SizedBox(height: 10),
          const Text('Estimated session: 30 kWh'),
          Text(
            'Estimated total: \$${(30 * charger.price).toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Text(
            'Demo only — no real card information is collected or stored.',
            style: TextStyle(color: AppTheme.secondary),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Pay later'),
        ),
        FilledButton(
          onPressed: () {
            final reservation = store.reservations.firstWhere(
              (r) => r.id == reservationId,
            );
            reservation.paid = true;
            store.refresh();
            Navigator.pop(context);
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                icon: const Icon(
                  Icons.check_circle,
                  color: AppTheme.green,
                  size: 56,
                ),
                title: const Text('Booking confirmed'),
                content: Text('Reference $reservationId'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Done'),
                  ),
                ],
              ),
            );
          },
          child: const Text('Confirm simulated payment'),
        ),
      ],
    ),
  );
}

class ReservationsPage extends StatefulWidget {
  const ReservationsPage({super.key, required this.store});
  final AppStore store;
  @override
  State<ReservationsPage> createState() => _ReservationsPageState();
}

class _ReservationsPageState extends State<ReservationsPage> {
  ReservationStatus selected = ReservationStatus.upcoming;

  @override
  Widget build(BuildContext context) {
    final reservations = widget.store.reservations
        .where((r) => r.status == selected)
        .toList();
    return PageScaffold(
      title: 'My Reservations',
      subtitle: 'Manage upcoming and past bookings',
      children: [
        SegmentedButton<ReservationStatus>(
          segments: const [
            ButtonSegment(
              value: ReservationStatus.upcoming,
              label: Text('Upcoming'),
            ),
            ButtonSegment(
              value: ReservationStatus.completed,
              label: Text('Completed'),
            ),
            ButtonSegment(
              value: ReservationStatus.cancelled,
              label: Text('Cancelled'),
            ),
          ],
          selected: {selected},
          onSelectionChanged: (v) => setState(() => selected = v.first),
        ),
        const SizedBox(height: 16),
        if (reservations.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Text(
                  'No reservations in this category.',
                  style: TextStyle(color: AppTheme.secondary),
                ),
              ),
            ),
          )
        else
          for (final reservation in reservations)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.green.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.ev_station_rounded,
                    color: AppTheme.green,
                  ),
                ),
                title: Text(
                  widget.store.stationById(reservation.stationId).name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  '${reservation.id} • ${reservation.chargerId}\n${reservation.date.day}/${reservation.date.month}/${reservation.date.year} at ${reservation.time}',
                ),
                isThreeLine: true,
                trailing: selected == ReservationStatus.upcoming
                    ? Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: () => _modify(context, reservation),
                            child: const Text('Modify'),
                          ),
                          TextButton(
                            onPressed: () => _cancel(context, reservation),
                            child: const Text('Cancel'),
                          ),
                        ],
                      )
                    : StatusBadge(
                        label:
                            selected.name[0].toUpperCase() +
                            selected.name.substring(1),
                        status: selected == ReservationStatus.completed,
                      ),
              ),
            ),
      ],
    );
  }

  void _cancel(BuildContext context, Reservation reservation) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel reservation?'),
        content: const Text('This will release the reserved charger slot.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep booking'),
          ),
          FilledButton(
            onPressed: () {
              widget.store.cancelReservation(reservation);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Cancel booking'),
          ),
        ],
      ),
    );
  }

  void _modify(BuildContext context, Reservation reservation) {
    DateTime date = reservation.date;
    String time = reservation.time;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Modify reservation'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                      initialDate: date,
                    );
                    if (picked != null) setDialogState(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('${date.day}/${date.month}/${date.year}'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: time,
                  decoration: const InputDecoration(labelText: 'Time'),
                  items:
                      ['09:00 AM', '10:30 AM', '12:00 PM', '2:30 PM', '5:00 PM']
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                  onChanged: (v) => setDialogState(() => time = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  widget.store.modifyReservation(reservation, date, time);
                  Navigator.pop(dialogContext);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                    ),
                  );
                }
              },
              child: const Text('Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}

class DriverHistoryPage extends StatelessWidget {
  const DriverHistoryPage({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Charging Sessions',
    subtitle: 'Track active and completed charging activity',
    children: [
      _ActiveSessionCard(store: store),
      const SizedBox(height: 16),
      const Text(
        'Charging history',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppTheme.navy,
        ),
      ),
      const SizedBox(height: 10),
      for (final session in store.sessions)
        Card(
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.green.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt_rounded, color: AppTheme.green),
            ),
            title: Text(store.stationById(session.stationId).name),
            subtitle: Text(
              '${session.date.day}/${session.date.month}/${session.date.year} • ${session.energy.toStringAsFixed(1)} kWh',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${session.cost.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  session.status,
                  style: const TextStyle(fontSize: 12, color: AppTheme.green),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

class _ActiveSessionCard extends StatefulWidget {
  const _ActiveSessionCard({required this.store});
  final AppStore store;
  @override
  State<_ActiveSessionCard> createState() => _ActiveSessionCardState();
}

class _ActiveSessionCardState extends State<_ActiveSessionCard> {
  bool active = false;
  double energy = 0;
  @override
  Widget build(BuildContext context) {
    final charger = widget.store.chargers.firstWhere(
      (c) => c.status == ChargerStatus.available,
    );
    final station = widget.store.stationById(charger.stationId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Active charging session',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                ),
                StatusBadge(
                  label: active ? 'Charging' : 'Ready',
                  status: active,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '${station.name} • ${charger.id}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              active
                  ? 'Energy delivered: ${energy.toStringAsFixed(1)} kWh • Estimated cost: \$${(energy * charger.price).toStringAsFixed(2)}'
                  : 'Check in to start a simulated charging session.',
              style: const TextStyle(color: AppTheme.secondary),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: active
                  ? OutlinedButton(
                      onPressed: () {
                        setState(() => active = false);
                        widget.store.sessions.insert(
                          0,
                          ChargingSession(
                            id: 'SES-${900 + widget.store.sessions.length}',
                            stationId: station.id,
                            chargerId: charger.id,
                            date: DateTime.now(),
                            energy: energy,
                            cost: energy * charger.price,
                            status: 'Completed',
                          ),
                        );
                        widget.store.refresh();
                      },
                      child: const Text('Complete session'),
                    )
                  : FilledButton(
                      onPressed: () => setState(() {
                        active = true;
                        energy = 12.6;
                      }),
                      child: const Text('Simulated check-in'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.store, required this.reservation});
  final AppStore store;
  final Reservation reservation;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Upcoming reservation',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.navy),
          ),
          const SizedBox(height: 12),
          Text(
            store.stationById(reservation.stationId).name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            '${reservation.date.day}/${reservation.date.month}/${reservation.date.year} • ${reservation.time}',
            style: const TextStyle(color: AppTheme.secondary),
          ),
        ],
      ),
    ),
  );
}

class _QuickSessionCard extends StatelessWidget {
  const _QuickSessionCard({required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bolt_rounded, color: AppTheme.green),
          const SizedBox(height: 10),
          const Text(
            'Vehicle readiness',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            '${store.battery}% battery • ${store.vehicle}',
            style: const TextStyle(color: AppTheme.secondary),
          ),
        ],
      ),
    ),
  );
}

class DriverProfilePage extends StatefulWidget {
  const DriverProfilePage({super.key, required this.store});
  final AppStore store;
  @override
  State<DriverProfilePage> createState() => _DriverProfilePageState();
}

class _DriverProfilePageState extends State<DriverProfilePage> {
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return PageScaffold(
      title: 'Driver Profile',
      subtitle: 'Manage your account and vehicle',
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: AppTheme.green,
                  child: Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  store.driverName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  store.driverEmail,
                  style: const TextStyle(color: AppTheme.secondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vehicle information',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 12),
                _ProfileRow(label: 'Vehicle', value: store.vehicle),
                _ProfileRow(label: 'Plate number', value: store.plate),
                _ProfileRow(label: 'Connector', value: store.connector),
                _ProfileRow(
                  label: 'Battery capacity',
                  value: '${store.battery.toStringAsFixed(0)} kWh',
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => _edit(context),
                  child: const Text('Edit profile'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _edit(BuildContext context) {
    final store = widget.store;
    final name = TextEditingController(text: store.driverName);
    final vehicle = TextEditingController(text: store.vehicle);
    final plate = TextEditingController(text: store.plate);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit profile'),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: vehicle,
                decoration: const InputDecoration(labelText: 'Vehicle'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: plate,
                decoration: const InputDecoration(labelText: 'Plate number'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                store.driverName = name.text.trim().isEmpty
                    ? store.driverName
                    : name.text.trim();
                store.vehicle = vehicle.text.trim().isEmpty
                    ? store.vehicle
                    : vehicle.text.trim();
                store.plate = plate.text.trim().isEmpty
                    ? store.plate
                    : plate.text.trim();
                store.refresh();
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.secondary)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
