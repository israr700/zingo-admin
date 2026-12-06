import 'package:flutter/material.dart';
import '../data.dart';
import '../nav.dart';
import 'dashboard.dart';
import 'orders.dart';
import 'fleet.dart';
import 'partners.dart';
import 'more.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int tab = 0;
  final s = AStore.i;

  @override
  void initState() {
    super.initState();
    s.addListener(_r);
  }

  @override
  void dispose() {
    s.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (did, _) {
        if (!did) setState(() => tab = 0);
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: tab, children: [
          Dashboard(onTab: (i) => setState(() => tab = i)),
          const OrdersTab(),
          const FleetTab(),
          const PartnersTab(),
          const MoreTab(),
        ]),
        bottomNavigationBar: MorphNav(
          index: tab,
          onTap: (i) => setState(() => tab = i),
          badges: [
            0,
            s.newOrders,
            s.applicants.where((a) => a.state == 0).length,
            s.rests.where((r) => r.state == 0).length,
            s.openTickets,
          ],
        ),
      ),
    );
  }
}
