import 'dart:async';
import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';
import 'auth.dart';
import 'orders.dart';
import 'fleet.dart';
import 'partners.dart';

class MoreTab extends StatelessWidget {
  const MoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AStore.i;
    final pad = MediaQuery.of(context).padding;
    final mods = [
      (Img.adMega, 'Promotions', 'Coupons & banners', Z.green, () => go(context, const PromotionsScreen())),
      (Img.adMoney, 'Finance', 'Payouts & revenue', Z.blue, () => go(context, const FinanceScreen())),
      (Img.adBell, 'Broadcast', 'Push to users', Z.orange, () => go(context, const BroadcastScreen())),
      (Img.adUsers, 'Support', '${s.openTickets} open tickets', Z.red, () => go(context, const SupportScreen())),
      (Img.adChart, 'Reports', 'Sales & growth', Z.yellowDeep, () => go(context, const ReportsScreen())),
      (Img.adMap, 'Zones & fees', 'Pricing rules', Z.greenDeep, () => go(context, const PlatformSettings())),
      (Img.adShield, 'Admin team', 'Roles & access', Z.ink, () => go(context, const TeamScreen())),
      (Img.adGear, 'Audit log', 'Every action', Z.sub, () => go(context, const AuditLog())),
    ];
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 120 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        const TabTitle('More', 'Tools to run Zingo'),
        const SizedBox(height: 14),
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            const Avatar('Israr', size: 58, color: Z.lime),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.admin, style: Z.h(19, color: Colors.white)),
                Text('israr@zingo.app', style: Z.t(12.5, color: Colors.white60)),
                const SizedBox(height: 6),
                Tag(s.role, color: Z.ink, bg: Z.lime, icon: Icons.verified_user_rounded),
              ]),
            ),
            CircleBtn(icon: Icons.edit_rounded, bg: Colors.white12, fg: Colors.white, onTap: () => toast(context, 'Profile editor opened')),
          ]),
        ),
        const SizedBox(height: 14),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            for (var i = 0; i < mods.length; i++)
              Reveal(
                delay: i * 60,
                scale: .85,
                child: Box(
                  padding: const EdgeInsets.all(14),
                  onTap: mods[i].$5,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 50,
                      height: 50,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(color: mods[i].$4.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
                      child: Image.asset(mods[i].$1),
                    ),
                    const Spacer(),
                    Text(mods[i].$2, style: Z.h(15.5)),
                    Text(mods[i].$3, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12)),
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.notifications_rounded, title: 'Notifications', sub: '${s.notifs.where((n) => !n.read).length} unread', color: Z.orange, onTap: () => go(context, const AdminNotifications())),
            RowItem(icon: Icons.settings_rounded, title: 'Platform settings', sub: 'Fees, surge, maintenance', color: Z.blue, onTap: () => go(context, const PlatformSettings())),
            RowItem(icon: Icons.info_rounded, title: 'About Zingo Admin', sub: 'Version 1.0.0', color: Z.sub, last: true, onTap: () => go(context, const AboutAdmin())),
          ]),
        ),
        const SizedBox(height: 16),
        GhostBtn(
          label: 'Sign out',
          icon: Icons.logout_rounded,
          color: Z.red,
          small: false,
          onTap: () async {
            final ok = await confirm(context, title: 'Sign out?', body: 'You will need your password and 2-step code to sign in again.', yes: 'Sign out');
            if (ok && context.mounted) goRoot(context, const AdminLogin());
          },
        ),
        const SizedBox(height: 14),
        Center(child: Text.rich(TextSpan(text: 'Zingo Admin v1.0 · Developed by ', style: Z.t(12), children: [TextSpan(text: 'Israr', style: Z.h(12))]))),
      ],
    );
  }
}

// ───────────────────────── search ─────────────────────────
class GlobalSearch extends StatefulWidget {
  const GlobalSearch({super.key});
  @override
  State<GlobalSearch> createState() => _GlobalSearchState();
}

class _GlobalSearchState extends State<GlobalSearch> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final s = AStore.i;
    final l = q.toLowerCase();
    final os = l.isEmpty ? <AOrder>[] : s.orders.where((o) => '${o.id} ${o.customer} ${o.rest}'.toLowerCase().contains(l)).toList();
    final rs = l.isEmpty ? <ARider>[] : s.riders.where((r) => r.name.toLowerCase().contains(l)).toList();
    final ps = l.isEmpty ? <ARest>[] : s.rests.where((r) => r.name.toLowerCase().contains(l)).toList();
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(children: [
              CircleBtn(icon: Icons.arrow_back_rounded, size: 44, onTap: () => Navigator.pop(context)),
              const SizedBox(width: 10),
              Expanded(child: ZField(hint: 'Orders, riders, restaurants…', icon: Icons.search_rounded, autofocus: true, onChanged: (v) => setState(() => q = v))),
            ]),
          ),
          Expanded(
            child: q.isEmpty
                ? ListView(padding: const EdgeInsets.all(20), children: [
                    Text('Try searching', style: Z.h(15)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final t in ['ZG-48231', 'Burger Lab', 'Daniel', 'Sakura', 'Leo']) ZChip(t, icon: Icons.history_rounded, onTap: () => setState(() => q = t)),
                    ]),
                  ])
                : (os.isEmpty && rs.isEmpty && ps.isEmpty)
                    ? const EmptyState(image: Img.stSearch, title: 'Nothing found', sub: 'Check the spelling or try an order ID.')
                    : ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 20), children: [
                        if (os.isNotEmpty) head('Orders · ${os.length}'),
                        for (final o in os) Padding(padding: const EdgeInsets.only(bottom: 10), child: OrderTile(o: o, onTap: () => go(context, OrderDetail(o: o)))),
                        if (rs.isNotEmpty) head('Riders · ${rs.length}'),
                        for (final r in rs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RiderTile(r: r)),
                        if (ps.isNotEmpty) head('Restaurants · ${ps.length}'),
                        for (final r in ps)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Box(
                              padding: const EdgeInsets.all(12),
                              onTap: () => go(context, RestDetail(r: r)),
                              child: Row(children: [
                                Image.asset(r.img, width: 46),
                                const SizedBox(width: 12),
                                Expanded(child: Text(r.name, style: Z.h(15))),
                                Text('★ ${r.rating}', style: Z.h(13)),
                              ]),
                            ),
                          ),
                      ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── notifications ─────────────────────────
class AdminNotifications extends StatefulWidget {
  const AdminNotifications({super.key});
  @override
  State<AdminNotifications> createState() => _AdminNotificationsState();
}

class _AdminNotificationsState extends State<AdminNotifications> {
  final s = AStore.i;
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Notifications',
      actions: [
        TextButton(
          onPressed: () {
            for (final n in s.notifs) {
              n.read = true;
            }
            s.ping();
            setState(() {});
          },
          child: Text('Read all', style: Z.h(13.5, color: Z.greenDeep)),
        ),
      ],
      children: [
        if (s.notifs.isEmpty) const EmptyState(image: Img.stEmpty, title: 'All clear', sub: 'System alerts will show up here.'),
        for (var i = 0; i < s.notifs.length; i++)
          Reveal(
            delay: i * 60,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Box(
                padding: const EdgeInsets.all(14),
                color: s.notifs[i].read ? Colors.white : const Color(0xFFF1FCDD),
                onTap: () {
                  setState(() => s.notifs[i].read = true);
                  s.ping();
                },
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  IconTile(s.notifs[i].icon, color: s.notifs[i].color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(s.notifs[i].title, style: Z.h(14.5))),
                        Text(s.notifs[i].time, style: Z.t(11)),
                      ]),
                      const SizedBox(height: 3),
                      Text(s.notifs[i].body, style: Z.t(13)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── promotions ─────────────────────────
class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});
  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final s = AStore.i;

  void create() {
    final code = TextEditingController(text: 'NEW15');
    var type = 0;
    sheet(
      context,
      StatefulBuilder(
        builder: (ctx, ss) => ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
          Text('New coupon', style: Z.h(22)),
          const SizedBox(height: 14),
          ZField(label: 'Code', hint: 'SUMMER20', icon: Icons.confirmation_number_rounded, controller: code),
          const SizedBox(height: 14),
          Text('Discount type', style: Z.h(14.5)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final t in const [(0, '% off'), (1, 'Flat \$'), (2, 'Free delivery')]) ZChip(t.$2, on: type == t.$1, onTap: () => ss(() => type = t.$1)),
          ]),
          const SizedBox(height: 14),
          const ZField(label: 'Value', hint: '15', icon: Icons.percent_rounded, keyboard: TextInputType.number),
          const SizedBox(height: 14),
          const ZField(label: 'Usage limit', hint: '1000', icon: Icons.people_rounded, keyboard: TextInputType.number),
          const SizedBox(height: 18),
          Btn(
            label: 'Create coupon',
            icon: Icons.add_rounded,
            onTap: () {
              final c = code.text.trim().toUpperCase();
              if (c.isEmpty) return;
              setState(() => s.coupons.insert(0, Coupon(c, ['15% off all orders', '\$5 off orders over \$20', 'Free delivery today'][type], 0, 1000, Z.green)));
              s.ping();
              toast(context, 'Coupon $c is live');
              Navigator.pop(ctx);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Promotions',
      sub: '${s.coupons.where((c) => c.active).length} active coupons',
      bottom: Btn(label: 'New coupon', icon: Icons.add_rounded, dark: true, onTap: create),
      children: [
        Container(
          height: 150,
          decoration: BoxDecoration(gradient: Z.grad, borderRadius: BorderRadius.circular(28)),
          child: Stack(children: [
            Positioned(right: -6, bottom: -6, child: Floaty(child: Image.asset(Img.adMega, height: 140))),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Coupon redemptions', style: Z.t(13, color: Colors.white70, w: FontWeight.w700)),
                CountUp(value: 5546, style: Z.h(34, color: Colors.white)),
                const Spacer(),
                Text('Saved customers \$21.4k this month', style: Z.h(13, color: Colors.white)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        for (final c in s.coupons)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Opacity(
              opacity: c.active ? 1.0 : .55,
              child: Box(
                padding: EdgeInsets.zero,
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Container(
                      width: 86,
                      decoration: BoxDecoration(color: c.color, borderRadius: const BorderRadius.horizontal(left: Radius.circular(24))),
                      child: const Center(child: Icon(Icons.confirmation_number_rounded, color: Colors.white, size: 34)),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Text(c.code, style: Z.h(17))),
                            ZSwitch(c.active, (v) {
                              setState(() => c.active = v);
                              toast(context, v ? '${c.code} activated' : '${c.code} paused', icon: Icons.confirmation_number_rounded, color: v ? Z.green : Z.orange);
                            }),
                          ]),
                          const SizedBox(height: 2),
                          Text(c.desc, style: Z.t(12.5)),
                          const SizedBox(height: 8),
                          ClipRRect(borderRadius: BorderRadius.circular(5), child: LinearProgressIndicator(value: c.used / c.limit, minHeight: 6, color: c.color, backgroundColor: Z.bg)),
                          const SizedBox(height: 4),
                          Text('${c.used} / ${c.limit} used', style: Z.t(11.5, w: FontWeight.w700)),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── finance ─────────────────────────
class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Finance',
      sub: 'December 2026',
      actions: [CircleBtn(icon: Icons.download_rounded, onTap: () => toast(context, 'Finance report exported', icon: Icons.picture_as_pdf_rounded))],
      children: [
        Box(
          gradient: Z.gradDark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Net platform revenue', style: Z.t(13, color: Colors.white60, w: FontWeight.w700)),
            CountUp(value: 96540, prefix: '\$', style: Z.h(36, color: Z.lime, w: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('+18.4% vs November', style: Z.t(12.5, color: Colors.white70, w: FontWeight.w700)),
            const SizedBox(height: 16),
            const Bars(values: [62.0, 71.0, 68.0, 80.0, 88.0, 96.5], labels: ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'], highlight: 5, height: 130, color: Z.lime, dim: Color(0x33FFFFFF)),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          child: Row(children: [
            const Donut(values: [58.0, 24.0, 11.0, 7.0], colors: [Z.green, Z.blue, Z.orange, Z.yellowDeep], size: 120, center: Icon(Icons.pie_chart_rounded, color: Z.sub)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(children: [
                for (final r in const [(Z.green, 'Commission', '58%'), (Z.blue, 'Delivery fees', '24%'), (Z.orange, 'Service fees', '11%'), (Z.yellowDeep, 'Zingo Pro', '7%')])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: r.$1, borderRadius: BorderRadius.circular(3))),
                      const SizedBox(width: 8),
                      Expanded(child: Text(r.$2, style: Z.t(13, color: Z.ink, w: FontWeight.w600))),
                      Text(r.$3, style: Z.h(13.5)),
                    ]),
                  ),
              ]),
            ),
          ]),
        ),
        head('Pending payouts'),
        for (final p in const [('Restaurants', '42 partners', 48210.0, Img.adStore), ('Riders', '86 riders', 21480.0, Img.adHelmet)])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Image.asset(p.$4, width: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.$1, style: Z.h(15.5)),
                    Text('${p.$2} · due Monday', style: Z.t(12.5)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(Z.money(p.$3), style: Z.h(15.5)),
                  const SizedBox(height: 4),
                  Tap(
                    onTap: () => confirm(context, title: 'Release ${p.$1.toLowerCase()} payouts?', body: '${Z.money(p.$3)} will be transferred now.', yes: 'Release', color: Z.green).then((ok) {
                      if (ok && context.mounted) toast(context, '${p.$1} payouts released');
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(10)),
                      child: Text('Pay now', style: Z.h(11.5, color: Z.lime)),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        head('Recent transactions'),
        for (final t in const [
          ('Payout · Burger Lab', '-\$2,140.00', 'Today 9:10 AM', false),
          ('Commission · Week 48', '+\$14,820.40', 'Yesterday', true),
          ('Refund · ZG-48190', '-\$18.40', 'Yesterday', false),
          ('Zingo Pro subscriptions', '+\$3,960.00', 'Dec 1', true),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Box(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                IconTile(t.$4 ? Icons.south_west_rounded : Icons.north_east_rounded, color: t.$4 ? Z.green : Z.red, size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.$1, style: Z.h(14)),
                    Text(t.$3, style: Z.t(11.5)),
                  ]),
                ),
                Text(t.$2, style: Z.h(14, color: t.$4 ? Z.greenDeep : Z.red)),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── broadcast ─────────────────────────
class BroadcastScreen extends StatefulWidget {
  const BroadcastScreen({super.key});
  @override
  State<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends State<BroadcastScreen> {
  int aud = 0;
  bool sending = false;
  final title = TextEditingController(text: 'Weekend feast is here 🍔');
  final body = TextEditingController(text: 'Get 20% off with WEEKEND20 — tonight only!');
  static const auds = [(Icons.public_rounded, 'Everyone', '48.2k'), (Icons.people_rounded, 'Customers', '41.6k'), (Icons.two_wheeler_rounded, 'Riders', '1.9k'), (Icons.storefront_rounded, 'Restaurants', '412')];

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Broadcast',
      sub: 'Send a push notification',
      bottom: sending
          ? Container(height: 58, decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(20)), child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Z.lime))))
          : SlideToAct(
              key: const ValueKey('send'),
              label: 'Slide to send to ${auds[aud].$3}',
              color: Z.orange,
              icon: Icons.send_rounded,
              onDone: () {
                setState(() => sending = true);
                Timer(const Duration(milliseconds: 1400), () {
                  if (!mounted) return;
                  toast(context, 'Sent to ${auds[aud].$3} ${auds[aud].$2.toLowerCase()} 🚀', icon: Icons.campaign_rounded, color: Z.orange);
                  Navigator.pop(context);
                });
              },
            ),
      children: [
        Text('Audience', style: Z.h(15)),
        const SizedBox(height: 10),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.3,
          children: [
            for (var i = 0; i < auds.length; i++)
              Tap(
                onTap: () => setState(() => aud = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: aud == i ? Z.ink : Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Row(children: [
                    Icon(auds[i].$1, color: aud == i ? Z.lime : Z.sub),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(auds[i].$2, style: Z.h(13.5, color: aud == i ? Colors.white : Z.ink)),
                        Text(auds[i].$3, style: Z.t(11.5, color: aud == i ? Colors.white60 : Z.sub)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        ZField(label: 'Title', hint: 'Title', icon: Icons.title_rounded, controller: title, onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        ZField(label: 'Message', hint: 'Message', icon: Icons.notes_rounded, controller: body, lines: 3, onChanged: (_) => setState(() {})),
        const SizedBox(height: 18),
        Text('Preview', style: Z.h(15)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .95), borderRadius: BorderRadius.circular(18)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Image.asset(aud == 2 ? Img.iconRider : Img.iconCustomer, width: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(aud == 2 ? 'ZINGO RIDER' : 'ZINGO', style: Z.t(10.5, w: FontWeight.w800)),
                    const Spacer(),
                    Text('now', style: Z.t(10.5)),
                  ]),
                  const SizedBox(height: 2),
                  Text(title.text, style: Z.h(14)),
                  Text(body.text, style: Z.t(12.5, color: Z.ink)),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.schedule_rounded, title: 'Schedule', sub: 'Send now', color: Z.blue, onTap: () => toast(context, 'Scheduler opened', icon: Icons.schedule_rounded)),
            RowItem(icon: Icons.location_on_rounded, title: 'Target zones', sub: 'All zones', color: Z.orange, last: true, onTap: () => toast(context, 'Zone picker opened', icon: Icons.location_on_rounded)),
          ]),
        ),
      ],
    );
  }
}

// ───────────────────────── support ─────────────────────────
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final s = AStore.i;
  bool open = true;
  static const pr = ['Low', 'Medium', 'High'];
  static const prc = [Z.green, Z.orange, Z.red];
  @override
  Widget build(BuildContext context) {
    final l = s.tickets.where((t) => t.open == open).toList();
    return Page2(
      title: 'Support tickets',
      sub: '${s.openTickets} open · avg reply 3 min',
      children: [
        Row(children: [
          Expanded(child: ZChip('Open ${s.tickets.where((t) => t.open).length}', on: open, onTap: () => setState(() => open = true))),
          const SizedBox(width: 8),
          Expanded(child: ZChip('Resolved ${s.tickets.where((t) => !t.open).length}', on: !open, color: Z.green, onTap: () => setState(() => open = false))),
        ]),
        const SizedBox(height: 14),
        if (l.isEmpty) const EmptyState(image: Img.stSuccess, title: 'Inbox zero 🎉', sub: 'Every ticket has been answered.'),
        for (final t in l)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              onTap: () async {
                await go(context, TicketChat(t: t));
                if (mounted) setState(() {});
              },
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(t.id, style: Z.h(13, color: Z.sub)),
                  const SizedBox(width: 8),
                  Tag(pr[t.priority], color: prc[t.priority], bg: prc[t.priority].withValues(alpha: .12)),
                  const Spacer(),
                  Text(t.time, style: Z.t(11.5)),
                ]),
                const SizedBox(height: 8),
                Text(t.subject, style: Z.h(15)),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(t.role == 'Rider' ? Icons.two_wheeler_rounded : (t.role == 'Restaurant' ? Icons.storefront_rounded : Icons.person_rounded), size: 15, color: Z.sub),
                  const SizedBox(width: 5),
                  Text('${t.from} · ${t.role}', style: Z.t(12.5)),
                ]),
              ]),
            ),
          ),
      ],
    );
  }
}

class TicketChat extends StatefulWidget {
  final Ticket t;
  const TicketChat({super.key, required this.t});
  @override
  State<TicketChat> createState() => _TicketChatState();
}

class _TicketChatState extends State<TicketChat> {
  final ctl = TextEditingController();
  late final msgs = <(String, bool)>[
    ('Hi, ${widget.t.subject.toLowerCase()}. Please help.', false),
  ];
  static const macros = ['Sorry about that! Refund issued.', 'Checking with the restaurant now.', 'Credit added to your wallet.', 'Issue fixed, please retry.'];

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  void send(String m) {
    if (m.trim().isEmpty) return;
    setState(() => msgs.add((m.trim(), true)));
    ctl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          TopBar(t.from, sub: '${t.id} · ${t.role}', actions: [
            if (t.open)
              TextButton.icon(
                onPressed: () {
                  setState(() => t.open = false);
                  AStore.i.ping();
                  toast(context, 'Ticket ${t.id} resolved');
                },
                icon: const Icon(Icons.check_circle_rounded, color: Z.green, size: 18),
                label: Text('Resolve', style: Z.h(13, color: Z.greenDeep)),
              )
            else
              const Tag('Resolved', icon: Icons.check_rounded),
          ]),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Box(
                color: Z.yellowSoft,
                shadow: const [],
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  const Icon(Icons.info_rounded, color: Z.yellowDeep),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.subject, style: Z.h(13.5))),
                ]),
              ),
              for (final m in msgs)
                Reveal(
                  dy: 10,
                  child: Align(
                    alignment: m.$2 ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(top: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .74),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: m.$2 ? Z.ink : Colors.white, borderRadius: BorderRadius.circular(18)),
                      child: Text(m.$1, style: Z.t(14, color: m.$2 ? Colors.white : Z.ink, w: FontWeight.w600)),
                    ),
                  ),
                ),
            ]),
          ),
          SizedBox(
            height: 44,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 14), children: [
              for (final m in macros) Padding(padding: const EdgeInsets.only(right: 8, bottom: 4), child: ZChip(m, icon: Icons.bolt_rounded, onTap: () => send(m))),
            ]),
          ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: ctl,
                  onSubmitted: send,
                  decoration: InputDecoration(
                    hintText: 'Reply…',
                    filled: true,
                    fillColor: Z.bg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              CircleBtn(icon: Icons.send_rounded, bg: Z.lime, fg: Z.ink, onTap: () => send(ctl.text)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── reports ─────────────────────────
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int m = 0;
  static const metrics = ['Orders', 'New users', 'Delivery time'];
  static const vals = [
    [820.0, 940.0, 1010.0, 980.0, 1180.0, 1284.0],
    [210.0, 260.0, 240.0, 320.0, 380.0, 410.0],
    [31.0, 29.0, 28.0, 27.0, 25.0, 24.0],
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Reports',
      sub: 'Last 6 months',
      actions: [CircleBtn(icon: Icons.ios_share_rounded, onTap: () => toast(context, 'Report shared as PDF', icon: Icons.picture_as_pdf_rounded))],
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < 3; i++) ZChip(metrics[i], on: m == i, onTap: () => setState(() => m = i)),
        ]),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(metrics[m], style: Z.t(13, w: FontWeight.w700)),
            CountUp(key: ValueKey(m), value: vals[m].last, suffix: m == 2 ? ' min' : '', style: Z.h(28)),
            const SizedBox(height: 12),
            LineChart(key: ValueKey('c$m'), values: vals[m], color: [Z.blue, Z.green, Z.orange][m], height: 170),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (final l in ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']) Text(l, style: Z.t(11)),
            ]),
          ]),
        ),
        head('Highlights'),
        for (final h in const [
          (Icons.emoji_events_rounded, 'Best day', 'Saturday, Dec 6 · 1,284 orders', Z.yellowDeep),
          (Icons.restaurant_rounded, 'Top cuisine', 'Biryani · 22% of orders', Z.orange),
          (Icons.location_city_rounded, 'Fastest zone', 'Park Street · 19 min avg', Z.green),
          (Icons.repeat_rounded, 'Repeat customers', '64% ordered again within 30 days', Z.blue),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                IconTile(h.$1, color: h.$4),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.$2, style: Z.h(15)),
                    Text(h.$3, style: Z.t(12.5)),
                  ]),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── platform settings ─────────────────────────
class PlatformSettings extends StatefulWidget {
  const PlatformSettings({super.key});
  @override
  State<PlatformSettings> createState() => _PlatformSettingsState();
}

class _PlatformSettingsState extends State<PlatformSettings> {
  final s = AStore.i;

  Widget slider(String t, double v, double min, double max, String Function(double) f, ValueChanged<double> on, Color c) => Box(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(t, style: Z.h(15)),
            const Spacer(),
            Text(f(v), style: Z.h(18, color: c)),
          ]),
          Slider(value: v, min: min, max: max, activeColor: c, inactiveColor: c.withValues(alpha: .15), onChanged: (x) => setState(() => on(x))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Zones & fees',
      sub: 'Changes apply to new orders',
      bottom: Btn(label: 'Save changes', dark: true, icon: Icons.save_rounded, onTap: () {
        s.ping();
        toast(context, 'Platform settings saved');
        Navigator.pop(context);
      }),
      children: [
        slider('Delivery fee', s.deliveryFee, 0, 6, (v) => Z.money(v), (v) => s.deliveryFee = v, Z.blue),
        const SizedBox(height: 12),
        slider('Service fee', s.serviceFee, 0, 3, (v) => Z.money(v), (v) => s.serviceFee = v, Z.orange),
        const SizedBox(height: 12),
        slider('Default commission', s.baseCommission, 5, 35, (v) => '${v.round()}%', (v) => s.baseCommission = v, Z.green),
        const SizedBox(height: 12),
        slider('Surge multiplier', s.surge, 1, 3, (v) => '${v.toStringAsFixed(1)}x', (v) => s.surge = double.parse(v.toStringAsFixed(1)), Z.red),
        const SizedBox(height: 12),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.local_fire_department_rounded, title: 'Auto surge', sub: 'When demand > 1.8x riders', color: Z.red, trailing: ZSwitch(s.surgeOn, (v) => setState(() => s.surgeOn = v))),
            RowItem(icon: Icons.person_add_rounded, title: 'New sign-ups', sub: 'Customers & riders can register', color: Z.green, trailing: ZSwitch(s.newSignups, (v) => setState(() => s.newSignups = v))),
            RowItem(
              icon: Icons.construction_rounded,
              title: 'Maintenance mode',
              sub: s.maintenance ? 'Apps show a maintenance screen' : 'All apps running',
              color: Z.orange,
              last: true,
              trailing: ZSwitch(s.maintenance, (v) async {
                if (v) {
                  final ok = await confirm(context, title: 'Turn on maintenance?', body: 'Customers and riders will not be able to place or deliver orders.', yes: 'Turn on', color: Z.orange);
                  if (!ok) return;
                }
                setState(() => s.maintenance = v);
              }),
            ),
          ]),
        ),
        head('Delivery zones'),
        for (final z in const [('Green Avenue', '3.5 km radius', true), ('Park Street', '3.0 km radius', true), ('Main Blvd', '4.0 km radius', true), ('Riverside', '2.5 km radius', false)])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                IconTile(Icons.map_rounded, color: z.$3 ? Z.green : Z.hint),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(z.$1, style: Z.h(15)),
                    Text(z.$2, style: Z.t(12.5)),
                  ]),
                ),
                Tag(z.$3 ? 'Active' : 'Paused', color: z.$3 ? Z.greenDeep : Z.sub, bg: z.$3 ? Z.greenSoft : Z.bg),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── team ─────────────────────────
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});
  static const team = [
    ('Israr', 'Super admin', 'Full access', true),
    ('Maya Chen', 'Support lead', 'Tickets, refunds, customers', true),
    ('Omar Ali', 'Ops manager', 'Orders, fleet, zones', true),
    ('Julia Ruiz', 'Finance', 'Payouts & reports', false),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Admin team',
      sub: '${team.length} members',
      bottom: Btn(label: 'Invite member', dark: true, icon: Icons.person_add_rounded, onTap: () => toast(context, 'Invite sent', icon: Icons.mail_rounded)),
      children: [
        for (final m in team)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Stack(clipBehavior: Clip.none, children: [
                  Avatar(m.$1, size: 48, color: Z.blue),
                  Positioned(right: 0, bottom: 0, child: Container(width: 13, height: 13, decoration: BoxDecoration(color: m.$4 ? Z.green : Z.hint, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
                ]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(m.$1, style: Z.h(15)),
                    Text(m.$3, style: Z.t(12)),
                  ]),
                ),
                Tag(m.$2, color: m.$2 == 'Super admin' ? Z.ink : Z.blue, bg: m.$2 == 'Super admin' ? Z.lime : Z.blueSoft),
              ]),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── audit log ─────────────────────────
class AuditLog extends StatelessWidget {
  const AuditLog({super.key});
  static const logs = [
    (Icons.check_circle_rounded, Z.green, 'Omar Ali accepted order ZG-48229', '2 min ago'),
    (Icons.replay_rounded, Z.red, 'Maya Chen refunded \$18.40 on ZG-48190', '18 min ago'),
    (Icons.local_fire_department_rounded, Z.orange, 'Israr enabled surge 1.5x in Green Avenue', '1 h ago'),
    (Icons.verified_rounded, Z.blue, 'Israr approved rider Priya S.', '3 h ago'),
    (Icons.block_rounded, Z.red, 'Omar Ali blocked rider Victor N.', 'Yesterday'),
    (Icons.confirmation_number_rounded, Z.green, 'Israr created coupon WEEKEND20', 'Yesterday'),
  ];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Audit log',
      sub: 'Every admin action is recorded',
      children: [
        for (var i = 0; i < logs.length; i++)
          Reveal(
            delay: i * 60,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(children: [
                IconTile(logs[i].$1, color: logs[i].$2, size: 38),
                if (i < logs.length - 1) Container(width: 2, height: 30, color: Z.line),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(logs[i].$3, style: Z.h(14, w: FontWeight.w700)),
                    Text(logs[i].$4, style: Z.t(12)),
                  ]),
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

// ───────────────────────── about ─────────────────────────
class AboutAdmin extends StatelessWidget {
  const AboutAdmin({super.key});
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'About',
      children: [
        const SizedBox(height: 10),
        Center(child: Floaty(child: Image.asset(Img.iconAdmin, width: 120))),
        const SizedBox(height: 12),
        Center(child: Text('Zingo Admin', style: Z.h(26))),
        Center(child: Text('Version 1.0.0 (build 1)', style: Z.t(13))),
        const SizedBox(height: 20),
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            const Icon(Icons.code_rounded, color: Z.lime, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Developed by Israr', style: Z.h(17, color: Colors.white)),
                Text('Flutter UI/UX · Zingo food delivery system', style: Z.t(12.5, color: Colors.white60)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.phone_iphone_rounded, title: 'Zingo customer app', sub: 'v1.0 · live', color: Z.green, onTap: () => toast(context, 'Customer app')),
            RowItem(icon: Icons.two_wheeler_rounded, title: 'Zingo Rider app', sub: 'v1.0 · live', color: Z.yellowDeep, last: true, onTap: () => toast(context, 'Rider app')),
          ]),
        ),
      ],
    );
  }
}
