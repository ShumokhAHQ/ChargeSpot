import 'package:flutter/material.dart';
import 'package:chargespot/application/services/app_store.dart';
import 'package:chargespot/core/theme/app_theme.dart';
import 'package:chargespot/data/models/models.dart';
import 'package:chargespot/presentation/auth/auth_pages.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(color: AppTheme.background),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 20 : 48,
                vertical: 32,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTheme.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'ChargeSpot',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 54),
                    const Text(
                      'Power Your Journey.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Find, book, and manage EV charging stations with ease.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: AppTheme.secondary),
                    ),
                    const SizedBox(height: 42),
                    narrow
                        ? Column(
                            children: [
                              _RoleCard(driver: true, store: store),
                              const SizedBox(height: 18),
                              _RoleCard(driver: false, store: store),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _RoleCard(driver: true, store: store),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: _RoleCard(driver: false, store: store),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.driver, required this.store});
  final bool driver;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 310),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppTheme.green.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              driver ? Icons.electric_car_rounded : Icons.dashboard_rounded,
              color: AppTheme.green,
              size: 34,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            driver ? "I'm a Driver" : "I'm an Administrator",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            driver
                ? 'Find charging stations, check availability, and book your charging session.'
                : 'Manage charging stations, chargers, users, and platform activity.',
            style: const TextStyle(height: 1.5, color: AppTheme.secondary),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: driver ? AppTheme.green : AppTheme.navy,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                final role = driver ? UserRole.driver : UserRole.administrator;
                store.setRole(role);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AuthPage(store: store, role: role),
                  ),
                );
              },
              child: Text(
                driver ? 'Continue as Driver' : 'Continue as Administrator',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
