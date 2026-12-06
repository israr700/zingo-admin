import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import '../widgets.dart';
import 'orders.dart';
import 'more.dart';
import 'partners.dart';

class Dashboard extends StatefulWidget {
  final ValueChanged<int> onTab;
  const Dashboard({super.key, required this.onTab});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final s = AStore.i;
  int range = 1;
  static const ranges = ['Today', '7 days', '30 days'];
  static const rev = [
    [420.0, 380.0, 610.0, 940.0, 1280.0, 1820.0, 2410.0, 1960.0],
    [9800.0, 11200.0, 10400.0, 12900.0, 14800.0, 17600.0, 12480.0],
    [52000.0, 61000.0, 58000.0, 66000.0, 71000.0, 69000.0, 78000.0, 82000.0],
  ];
  static const prev = [
    [380.0, 400.0, 520.0, 820.0, 1100.0, 1500.0, 2100.0, 1800.0],
    [8800.0, 9900.0, 9800.0, 11000.0, 12600.0, 15100.0, 11900.0],
    [48000.0, 52000.0, 55000.0, 58000.0, 62000.0, 64000.0, 66000.0, 70000.0],
  ];
  static const totals = [12480.0, 89180.0, 537000.0];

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
    final pad = MediaQuery.of(context).padding;
    final unread = s.notifs.where((n) => !n.read).length;
    final counts = List.generate(5, (i) => s.orders.where((o) => o.status == i).length.toDouble());
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 120 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(16)),
            child: Image.asset(Img.iconAdmin),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Good evening, ${s.admin}', style: Z.h(19)),
              Text('${s.role} · Sat, Dec 6', style: Z.t(12.5)),
            ]),
          ),
          CircleBtn(icon: Icons.search_rounded, onTap: () => go(context, const GlobalSearch())),
          const SizedBox(width: 8),
          CircleBtn(icon: Icons.notifications_rounded, badge: unread, onTap: () => go(context, const AdminNotifications())),
        ]),
        const SizedBox(height: 16),
        // live banner
        Reveal(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(gradient: Z.gradDark, borderRadius: BorderRadius.circular(26), boxShadow: Z.glow(Z.ink, .25)),
            child: Row(children: [
              Pulse(color: Z.lime, size: 52, child: Container(width: 14, height: 14, decoration: const BoxDecoration(color: Z.lime, shape: BoxShape.circle))),
              const SizedBox(width: 6),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('System live · All services healthy', style: Z.h(14.5, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text('${s.live} active orders · ${s.onlineRiders} riders online', style: Z.t(12.5, color: Colors.white60)),
                ]),
              ),
              Tap(
                onTap: () => widget.onTab(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: Z.lime, borderRadius: BorderRadius.circular(14)),
                  child: Text('Live', style: Z.h(13)),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.28,
          children: const [
            Reveal(delay: 0, child: Kpi(label: 'Revenue today', value: 12480, prefix: '\$', trend: '12%', img: Img.adMoney, tint: Z.green)),
            Reveal(delay: 80, child: Kpi(label: 'Orders today', value: 1284, trend: '8%', img: Img.adChart, tint: Z.blue)),
            Reveal(delay: 160, child: Kpi(label: 'Riders online', value: 86, trend: '5%', img: Img.adHelmet, tint: Z.yellowDeep)),
            Reveal(delay: 240, child: Kpi(label: 'Avg delivery', value: 24, suffix: ' min', trend: '3%', up: false, img: Img.adMap, tint: Z.orange)),
          ],
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Gross revenue', style: Z.t(13, w: FontWeight.w700)),
                  CountUp(key: ValueKey('r$range'), value: totals[range], prefix: '\$', style: Z.h(26)),
                ]),
              ),
              const Tag('+14.2%', icon: Icons.trending_up_rounded),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(ranges[i], on: range == i, onTap: () => setState(() => range = i))),
            ]),
            const SizedBox(height: 14),
            LineChart(key: ValueKey('l$range'), values: rev[range], compare: prev[range], color: Z.greenDeep, height: 170),
            const SizedBox(height: 10),
            Row(children: [
              Container(width: 14, height: 4, decoration: BoxDecoration(color: Z.greenDeep, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text('This period', style: Z.t(12)),
              const SizedBox(width: 16),
              Container(width: 14, height: 4, decoration: BoxDecoration(color: Z.hint, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text('Previous', style: Z.t(12)),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          child: Row(children: [
            Donut(
              values: counts.every((c) => c == 0) ? [1.0] : counts,
              colors: orderColors,
              size: 130,
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${s.orders.length}', style: Z.h(24)),
                Text('orders', style: Z.t(11)),
              ]),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: orderColors[i], borderRadius: BorderRadius.circular(3))),
                      const SizedBox(width: 8),
                      Expanded(child: Text(orderStates[i], style: Z.t(13, color: Z.ink, w: FontWeight.w600))),
                      Text('${counts[i].toInt()}', style: Z.h(14)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        head('Quick actions'),
        Row(children: [
          Expanded(child: _qa(Icons.campaign_rounded, 'Broadcast', Z.orange, () => go(context, const BroadcastScreen()))),
          const SizedBox(width: 10),
          Expanded(child: _qa(Icons.confirmation_number_rounded, 'Coupons', Z.green, () => go(context, const PromotionsScreen()))),
          const SizedBox(width: 10),
          Expanded(child: _qa(Icons.how_to_reg_rounded, 'Approvals', Z.blue, () => widget.onTab(2))),
          const SizedBox(width: 10),
          Expanded(child: _qa(Icons.bar_chart_rounded, 'Reports', Z.red, () => go(context, const ReportsScreen()))),
        ]),
        head('Live fleet', action: 'Open map', onTap: () => widget.onTab(2), sub: '${s.onlineRiders} riders online now'),
        Tap(
          onTap: () => widget.onTab(2),
          scale: .98,
          child: ClipRRect(borderRadius: BorderRadius.circular(26), child: const SizedBox(height: 200, child: FleetMap(riders: 8, zones: true))),
        ),
        head('Live orders', action: 'All orders', onTap: () => widget.onTab(1)),
        for (final o in s.orders.where((o) => o.status < 3).take(3))
          Padding(padding: const EdgeInsets.only(bottom: 10), child: OrderTile(o: o, onTap: () => go(context, OrderDetail(o: o)))),
        head('Top restaurants', action: 'Partners', onTap: () => widget.onTab(3)),
        Box(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          child: Column(children: [
            for (final r in (s.rests.where((r) => r.state == 1).toList()..sort((a, b) => b.revenue.compareTo(a.revenue))).take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Tap(
                  onTap: () => go(context, RestDetail(r: r)),
                  child: Row(children: [
                    Container(width: 42, height: 42, padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: Z.yellowSoft, borderRadius: BorderRadius.circular(13)), child: Image.asset(r.img)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(14))),
                          Text(Z.compact(r.revenue), style: Z.h(13.5, color: Z.greenDeep)),
                        ]),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: r.revenue / 22150),
                            duration: const Duration(milliseconds: 1200),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 6, color: Z.green, backgroundColor: Z.greenSoft),
                          ),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        if (s.surgeOn)
          Box(
            gradient: Z.gradSun,
            child: Row(children: [
              Image.asset(Img.rwFire, width: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Surge ${s.surge}x active', style: Z.h(15.5)),
                  Text('Green Avenue · demand is 2.3x higher than riders', style: Z.t(12.5, color: Z.ink)),
                ]),
              ),
              Tap(
                onTap: () {
                  s.surgeOn = false;
                  s.ping();
                  toast(context, 'Surge pricing turned off', icon: Icons.local_fire_department_rounded, color: Z.orange);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(12)),
                  child: Text('Stop', style: Z.h(12.5, color: Colors.white)),
                ),
              ),
            ]),
          ),
      ],
    );
  }

  Widget _qa(IconData i, String l, Color c, VoidCallback f) => Box(
        padding: const EdgeInsets.symmetric(vertical: 14),
        onTap: f,
        child: Column(children: [
          IconTile(i, color: c, size: 44),
          const SizedBox(height: 6),
          FittedBox(child: Text(l, style: Z.h(12.5))),
        ]),
      );
}
