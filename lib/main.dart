import 'package:flutter/material.dart';
import 'package:chargespot/application/services/app_store.dart';
import 'package:chargespot/core/theme/app_theme.dart';
import 'package:chargespot/presentation/role_selection_page.dart';

void main() {
  runApp(const ChargeSpotApp());
}

class ChargeSpotApp extends StatelessWidget {
  const ChargeSpotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ChargeSpot',
      theme: AppTheme.light(),
      home: RoleSelectionPage(store: AppStore()),
    );
  }
}
