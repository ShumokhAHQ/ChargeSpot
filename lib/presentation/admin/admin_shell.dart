import 'package:flutter/material.dart';
import 'package:chargespot/application/services/app_store.dart';
import 'package:chargespot/core/theme/app_theme.dart';
import 'package:chargespot/data/models/models.dart';
import 'package:chargespot/presentation/role_selection_page.dart';
import 'package:chargespot/presentation/driver/driver_shell.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.store});
  final AppStore store;
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;
  final labels = const [
    (Icons.dashboard_rounded, 'Dashboard'),
    (Icons.ev_station_rounded, 'Stations'),
    (Icons.power_outlined, 'Chargers'),
    (Icons.people_outline_rounded, 'Users'),
    (Icons.calendar_month_outlined, 'Reservations'),
    (Icons.sensors_rounded, 'Monitoring'),
    (Icons.bar_chart_rounded, 'Reports'),
    (Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 900;
    final pages = [
      AdminDashboard(store: widget.store),
      StationManagement(store: widget.store),
      ChargerManagement(store: widget.store),
      const _UserManagement(),
      ReservationManagement(store: widget.store),
      ChargerMonitoring(store: widget.store),
      ReportsPage(store: widget.store),
      AdminProfile(store: widget.store),
    ];
    return Scaffold(
      drawerScrimColor: const Color(0x66000000),
      appBar: narrow
          ? AppBar(
              title: Text(labels[index].$2),
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            )
          : AppBar(
              title: Text(labels[index].$2),
              actions: [
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: CircleAvatar(
                    backgroundColor: AppTheme.green,
                    child: Text('A', style: TextStyle(color: Colors.white)),
                  ),
                ),
                IconButton(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
      drawer: narrow
          ? Drawer(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              child: _AdminDrawer(
                labels: labels,
                index: index,
                onSelect: (v) => setState(() {
                  index = v;
                  Navigator.pop(context);
                }),
                onLogout: _logout,
              ),
            )
          : null,
      body: Row(
        children: [
          if (!narrow)
            Container(
              width: 230,
              color: Colors.white,
              child: _AdminDrawer(
                labels: labels,
                index: index,
                onSelect: (v) => setState(() => index = v),
                onLogout: _logout,
              ),
            ),
          Expanded(
            child: IndexedStack(index: index, children: pages),
          ),
        ],
      ),
    );
  }

  void _logout() {
    widget.store.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => RoleSelectionPage(store: widget.store)),
      (_) => false,
    );
  }
}

class _UserManagement extends StatefulWidget {
  const _UserManagement();
  @override
  State<_UserManagement> createState() => _UserManagementState();
}

class _UserManagementState extends State<_UserManagement> {
  bool active = true;
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'User Management',
    subtitle: 'Registered driver accounts',
    actions: [
      FilterChip(
        label: Text(active ? 'Active accounts' : 'Suspended accounts'),
        selected: true,
        onSelected: (_) => setState(() => active = !active),
      ),
    ],
    children: [
      TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.search),
          hintText: 'Search drivers',
        ),
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: AppTheme.green,
            child: Text('AM', style: TextStyle(color: Colors.white)),
          ),
          title: const Text(
            'Alex Morgan',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: const Text('alex@example.com\nTesla Model 3 • EV-2048'),
          isThreeLine: true,
          trailing: TextButton(
            onPressed: () => setState(() => active = !active),
            child: Text(active ? 'Suspend' : 'Activate'),
          ),
        ),
      ),
    ],
  );
}

class ReservationManagement extends StatefulWidget {
  const ReservationManagement({super.key, required this.store});
  final AppStore store;
  @override
  State<ReservationManagement> createState() => _ReservationManagementState();
}

class _ReservationManagementState extends State<ReservationManagement> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reservations = widget.store.reservations
        .where(
          (r) =>
              r.id.toLowerCase().contains(search.text.toLowerCase()) ||
              r.chargerId.toLowerCase().contains(search.text.toLowerCase()),
        )
        .toList();
    return PageScaffold(
      title: 'Reservation Management',
      subtitle: 'All platform bookings',
      children: [
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search booking reference or charger',
          ),
        ),
        const SizedBox(height: 12),
        for (final reservation in reservations)
          Card(
            child: ListTile(
              title: Text(
                reservation.id,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                'Alex Morgan • ${widget.store.stationById(reservation.stationId).name}\n${reservation.chargerId} • ${reservation.date.day}/${reservation.date.month}/${reservation.date.year} • ${reservation.time}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  StatusBadge(
                    label: reservation.paid ? 'Paid' : 'Pending',
                    status: reservation.paid,
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label:
                        reservation.status.name[0].toUpperCase() +
                        reservation.status.name.substring(1),
                    status: reservation.status == ReservationStatus.upcoming,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ChargerMonitoring extends StatefulWidget {
  const ChargerMonitoring({super.key, required this.store});
  final AppStore store;
  @override
  State<ChargerMonitoring> createState() => _ChargerMonitoringState();
}

class _ChargerMonitoringState extends State<ChargerMonitoring> {
  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Charger Monitoring',
    subtitle: 'Simulated IoT sensor status • demo data',
    children: [
      const Card(
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.sensors_rounded, color: AppTheme.green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Status values are simulated and not connected to physical hardware.',
                  style: TextStyle(color: AppTheme.secondary),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      for (final charger in widget.store.chargers)
        Card(
          child: ListTile(
            leading: const Icon(Icons.power_rounded, color: AppTheme.green),
            title: Text(
              charger.id,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(widget.store.stationById(charger.stationId).name),
            trailing: DropdownButton<ChargerStatus>(
              value: charger.status,
              underline: const SizedBox(),
              items: ChargerStatus.values
                  .map(
                    (v) => DropdownMenuItem(
                      value: v,
                      child: Text(
                        v.name == 'outOfService' ? 'Out of Service' : v.name,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() {
                charger.status = v!;
                widget.store.refresh();
              }),
            ),
          ),
        ),
    ],
  );
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Reports & Analytics',
    subtitle: 'Revenue, usage, and reservation trends',
    actions: [
      OutlinedButton.icon(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV export prepared in demo mode.')),
        ),
        icon: const Icon(Icons.download_rounded),
        label: const Text('Export report'),
      ),
    ],
    children: [
      const Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _ReportCard(title: 'Revenue', value: '\$12,480', change: '+8.4%'),
          _ReportCard(title: 'Sessions', value: '638', change: '+12.1%'),
          _ReportCard(title: 'Utilization', value: '74%', change: '+3.8%'),
          _ReportCard(title: 'Cancellations', value: '6.2%', change: '-1.4%'),
        ],
      ),
      const SizedBox(height: 18),
      _ChartCard(
        title: 'Monthly revenue',
        labels: const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
        values: const [58, 72, 68, 84, 91, 98],
      ),
    ],
  );
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.title,
    required this.value,
    required this.change,
  });
  final String title, value, change;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppTheme.secondary)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Text(
              change,
              style: const TextStyle(
                color: AppTheme.green,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AdminProfile extends StatefulWidget {
  const AdminProfile({super.key, required this.store});
  final AppStore store;
  @override
  State<AdminProfile> createState() => _AdminProfileState();
}

class _AdminProfileState extends State<AdminProfile> {
  String name = 'Platform Administrator';
  @override
  Widget build(BuildContext context) => PageScaffold(
    title: 'Administrator Profile',
    subtitle: 'Account and security information',
    children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: AppTheme.navy,
                child: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'admin@chargespot.com',
                style: TextStyle(color: AppTheme.secondary),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () {
                  final controller = TextEditingController(text: name);
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Edit administrator profile'),
                      content: TextField(
                        controller: controller,
                        decoration: const InputDecoration(labelText: 'Name'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () {
                            setState(
                              () => name = controller.text.trim().isEmpty
                                  ? name
                                  : controller.text.trim(),
                            );
                            Navigator.pop(context);
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text('Edit profile'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  widget.store.logout();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (_) => RoleSelectionPage(store: widget.store),
                    ),
                    (_) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _AdminDrawer extends StatelessWidget {
  const _AdminDrawer({
    required this.labels,
    required this.index,
    required this.onSelect,
    required this.onLogout,
  });
  final List<(IconData, String)> labels;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;
  @override
  Widget build(BuildContext context) => SafeArea(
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
        for (int i = 0; i < labels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              selected: i == index,
              selectedTileColor: AppTheme.green.withValues(alpha: 0.10),
              leading: Icon(
                labels[i].$1,
                color: i == index ? AppTheme.green : AppTheme.secondary,
              ),
              title: Text(
                labels[i].$2,
                style: TextStyle(
                  fontSize: 13,
                  color: i == index ? AppTheme.green : AppTheme.navy,
                  fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              onTap: () => onSelect(i),
            ),
          ),
        const Spacer(),
        TextButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
        const SizedBox(height: 12),
      ],
    ),
  );
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key, required this.store});
  final AppStore store;
  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Platform overview',
      subtitle: 'Monday, 4 December • Live demo data',
      actions: [
        DropdownButton<String>(
          value: 'Weekly',
          items: [
            'Daily',
            'Weekly',
            'Monthly',
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (_) {},
        ),
      ],
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _AdminMetric(
              width: 175,
              title: 'Total stations',
              value: '${store.stations.length}',
              icon: Icons.ev_station_rounded,
            ),
            _AdminMetric(
              width: 175,
              title: 'Active stations',
              value:
                  '${store.stations.where((s) => s.status == 'Active').length}',
              icon: Icons.check_circle_outline,
            ),
            _AdminMetric(
              width: 175,
              title: 'Total chargers',
              value: '${store.chargers.length}',
              icon: Icons.power_rounded,
            ),
            _AdminMetric(
              width: 175,
              title: 'Available',
              value:
                  '${store.chargers.where((c) => c.status == ChargerStatus.available).length}',
              icon: Icons.flash_on_rounded,
            ),
            _AdminMetric(
              width: 175,
              title: 'Sessions today',
              value: '38',
              icon: Icons.today_rounded,
            ),
            _AdminMetric(
              width: 175,
              title: 'Revenue',
              value: '\$12,480',
              icon: Icons.payments_outlined,
            ),
          ],
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final charts = [
              const _ChartCard(
                title: 'Charger utilization',
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
                values: [62, 78, 55, 84, 71, 92],
              ),
              const _ChartCard(
                title: 'Reservation trend',
                labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
                values: [48, 66, 61, 76, 70, 88],
              ),
            ];
            if (constraints.maxWidth > 850) {
              return Row(
                children: [
                  Expanded(child: charts[0]),
                  const SizedBox(width: 12),
                  Expanded(child: charts[1]),
                ],
              );
            }
            return Column(
              children: [charts[0], const SizedBox(height: 12), charts[1]],
            );
          },
        ),
      ],
    );
  }
}

class _AdminMetric extends StatelessWidget {
  const _AdminMetric({
    required this.width,
    required this.title,
    required this.value,
    required this.icon,
  });
  final double width;
  final String title, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.green),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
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

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.labels,
    required this.values,
  });
  final String title;
  final List<String> labels;
  final List<double> values;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: values[i] * 1.25,
                              decoration: BoxDecoration(
                                color: i == values.length - 1
                                    ? AppTheme.green
                                    : AppTheme.green.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              labels[i],
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppTheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StationManagement extends StatefulWidget {
  const StationManagement({super.key, required this.store});
  final AppStore store;
  @override
  State<StationManagement> createState() => _StationManagementState();
}

class _StationManagementState extends State<StationManagement> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stations = widget.store.stations
        .where(
          (s) =>
              s.name.toLowerCase().contains(search.text.toLowerCase()) ||
              s.address.toLowerCase().contains(search.text.toLowerCase()),
        )
        .toList();
    return PageScaffold(
      title: 'Station Management',
      subtitle: 'Add, edit, and monitor charging stations',
      actions: [
        FilledButton.icon(
          onPressed: () => _editStation(context),
          icon: const Icon(Icons.add),
          label: const Text('Add station'),
        ),
      ],
      children: [
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search stations',
          ),
        ),
        const SizedBox(height: 12),
        for (final station in stations)
          Card(
            child: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.green.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.ev_station_rounded,
                  color: AppTheme.green,
                ),
              ),
              title: Text(
                station.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${station.address}\n${station.lat.toStringAsFixed(4)}, ${station.lng.toStringAsFixed(4)}',
              ),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  StatusBadge(
                    label: station.status,
                    status: station.status == 'Active',
                  ),
                  IconButton(
                    onPressed: () => _editStation(context, station),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    onPressed: () => _delete(context, station),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _editStation(BuildContext context, [Station? existing]) {
    final name = TextEditingController(text: existing?.name);
    final address = TextEditingController(text: existing?.address);
    String status = existing?.status ?? 'Active';
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add station' : 'Edit station'),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Station name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: ['Active', 'Maintenance']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => status = v!,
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
              if (name.text.trim().isEmpty || address.text.trim().isEmpty) {
                return;
              }
              if (existing == null) {
                final id =
                    'S${(widget.store.stations.length + 1).toString().padLeft(2, '0')}';
                widget.store.stations.add(
                  Station(
                    id: id,
                    name: name.text.trim(),
                    address: address.text.trim(),
                    distance: 5.0,
                    price: 0.40,
                    status: status,
                    lat: 40.72,
                    lng: -74.01,
                    description: 'Newly configured charging station.',
                  ),
                );
              } else {
                widget.store.stations.remove(existing);
                widget.store.stations.add(
                  Station(
                    id: existing.id,
                    name: name.text.trim(),
                    address: address.text.trim(),
                    distance: existing.distance,
                    price: existing.price,
                    status: status,
                    lat: existing.lat,
                    lng: existing.lng,
                    description: existing.description,
                  ),
                );
              }
              widget.store.refresh();
              setState(() {});
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _delete(BuildContext context, Station station) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete station?'),
        content: Text('Delete ${station.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              widget.store.stations.remove(station);
              widget.store.chargers.removeWhere(
                (c) => c.stationId == station.id,
              );
              widget.store.refresh();
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class ChargerManagement extends StatefulWidget {
  const ChargerManagement({super.key, required this.store});
  final AppStore store;
  @override
  State<ChargerManagement> createState() => _ChargerManagementState();
}

class _ChargerManagementState extends State<ChargerManagement> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chargers = widget.store.chargers
        .where(
          (c) =>
              c.id.toLowerCase().contains(search.text.toLowerCase()) ||
              c.connector.toLowerCase().contains(search.text.toLowerCase()),
        )
        .toList();
    return PageScaffold(
      title: 'Charger Management',
      subtitle: 'Configure ports and charging types',
      actions: [
        FilledButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.add),
          label: const Text('Add charger'),
        ),
      ],
      children: [
        TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search chargers',
          ),
        ),
        const SizedBox(height: 12),
        for (final charger in chargers)
          Card(
            child: ListTile(
              leading: const Icon(Icons.power_rounded, color: AppTheme.green),
              title: Text(
                charger.id,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${widget.store.stationById(charger.stationId).name}\n${charger.connector} • ${charger.type} • \$${charger.price.toStringAsFixed(2)}/kWh',
              ),
              isThreeLine: true,
              trailing: Wrap(
                children: [
                  StatusBadge(
                    label: charger.status.name == 'outOfService'
                        ? 'Out of Service'
                        : charger.status.name[0].toUpperCase() +
                              charger.status.name.substring(1),
                    status: charger.status == ChargerStatus.available,
                  ),
                  IconButton(
                    onPressed: () => _edit(context, charger),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _edit(BuildContext context, [Charger? existing]) {
    String stationId = existing?.stationId ?? widget.store.stations.first.id;
    String connector = existing?.connector ?? 'CCS';
    String type = existing?.type ?? 'DC';
    ChargerStatus status = existing?.status ?? ChargerStatus.available;
    final id = TextEditingController(text: existing?.id);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add charger' : 'Edit charger'),
        content: SizedBox(
          width: 430,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: id,
                decoration: const InputDecoration(labelText: 'Charger ID'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: stationId,
                decoration: const InputDecoration(labelText: 'Station'),
                items: widget.store.stations
                    .map(
                      (s) => DropdownMenuItem(value: s.id, child: Text(s.name)),
                    )
                    .toList(),
                onChanged: (v) => stationId = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: connector,
                decoration: const InputDecoration(labelText: 'Connector'),
                items: ['CCS', 'Type 2', 'CHAdeMO']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => connector = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Charging type'),
                items: ['AC', 'DC']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) => type = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ChargerStatus>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: ChargerStatus.values
                    .map((v) => DropdownMenuItem(value: v, child: Text(v.name)))
                    .toList(),
                onChanged: (v) => status = v!,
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
              if (id.text.trim().isEmpty) return;
              if (existing == null) {
                widget.store.chargers.add(
                  Charger(
                    id: id.text.trim(),
                    stationId: stationId,
                    connector: connector,
                    type: type,
                    price: type == 'DC' ? 0.42 : 0.32,
                    status: status,
                  ),
                );
              } else {
                existing.stationId = stationId;
                existing.connector = connector;
                existing.type = type;
                existing.status = status;
              }
              widget.store.refresh();
              setState(() {});
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
