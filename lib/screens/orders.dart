import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import '../widgets.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});
  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  final s = AStore.i;
  int filter = -1;
  String q = '';
  Timer? t;
  int next = 48232;
  static const extra = [
    ('Hana Y.', 'Ramen Ya', Img.dRamen, 'Park Street', ['Spicy Miso Ramen'], 15.40),
    ('Tom B.', 'Burger Lab', Img.dBurger, 'Main Blvd', ['Classic Burger', 'Shake'], 17.20),
    ('Zara Q.', 'Sweet Tooth', Img.dPancakes, 'Riverside', ['Pancake Stack'], 9.80),
  ];

  @override
  void initState() {
    super.initState();
    s.addListener(_r);
    t = Timer.periodic(const Duration(seconds: 22), (_) {
      final e = extra[next % extra.length];
      s.orders.insert(0, AOrder('ZG-${next++}', e.$1, e.$2, e.$3, e.$4, 'Just now', 'Card', e.$5, e.$6, 0));
      if (s.orders.length > 30) s.orders.removeLast();
      s.ping();
    });
  }

  @override
  void dispose() {
    t?.cancel();
    s.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final list = s.orders.where((o) {
      if (filter >= 0 && o.status != filter) return false;
      if (q.isNotEmpty && !'${o.id} ${o.customer} ${o.rest} ${o.rider}'.toLowerCase().contains(q.toLowerCase())) return false;
      return true;
    }).toList();
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 120 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        TabTitle('Orders', '${s.live} live · ${s.newOrders} waiting for action', actions: [
          CircleBtn(icon: Icons.file_download_rounded, onTap: () => toast(context, 'Orders exported to CSV', icon: Icons.table_chart_rounded)),
        ]),
        const SizedBox(height: 14),
        ZField(hint: 'Search order ID, customer, restaurant, rider', icon: Icons.search_rounded, onChanged: (v) => setState(() => q = v)),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            Padding(padding: const EdgeInsets.only(right: 8), child: ZChip('All ${s.orders.length}', on: filter == -1, onTap: () => setState(() => filter = -1))),
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ZChip('${orderStates[i]} ${s.orders.where((o) => o.status == i).length}', on: filter == i, color: orderColors[i], onTap: () => setState(() => filter = i)),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty) const Padding(padding: EdgeInsets.only(top: 30), child: EmptyState(image: Img.stSearch, title: 'No orders here', sub: 'Try another status or search term.')),
        for (final o in list)
          Padding(
            key: ValueKey(o.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: Reveal(dy: 16, child: OrderTile(o: o, onTap: () => go(context, OrderDetail(o: o)))),
          ),
      ],
    );
  }
}

// ───────────────────────── order detail ─────────────────────────
class OrderDetail extends StatefulWidget {
  final AOrder o;
  const OrderDetail({super.key, required this.o});
  @override
  State<OrderDetail> createState() => _OrderDetailState();
}

class _OrderDetailState extends State<OrderDetail> {
  final s = AStore.i;
  AOrder get o => widget.o;

  void setStatus(int v, String msg) {
    HapticFeedback.mediumImpact();
    setState(() => o.status = v);
    s.ping();
    toast(context, msg, icon: orderIcons[v], color: orderColors[v]);
  }

  void assign() {
    final free = s.riders.where((r) => r.status == 1 && !r.blocked).toList();
    sheet(
      context,
      ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
        Text('Assign a rider', style: Z.h(22)),
        Text('Nearest available riders to ${o.rest}', style: Z.t(13.5)),
        const SizedBox(height: 14),
        if (free.isEmpty) Text('No free riders right now.', style: Z.t(14)),
        for (var i = 0; i < free.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  o.rider = free[i].name;
                  if (o.status == 0) o.status = 1;
                });
                free[i].status = 2;
                s.ping();
                toast(context, '${free[i].name} assigned to #${o.id}', icon: Icons.electric_scooter_rounded);
              },
              child: Row(children: [
                Avatar(free[i].name, size: 44, color: Z.yellowDeep),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(free[i].name, style: Z.h(15)),
                    Text('${free[i].vehicle} · ★ ${free[i].rating} · ${free[i].zone}', style: Z.t(12.5)),
                  ]),
                ),
                Tag('${(0.6 + i * 0.7).toStringAsFixed(1)} km', color: Z.blue, bg: Z.blueSoft),
              ]),
            ),
          ),
      ]),
    );
  }

  void refund() {
    sheet(context, _RefundSheet(o: o));
  }

  Widget step(int i, String t, String time) {
    final done = o.status != 4 && o.status >= i;
    return Expanded(
      child: Column(children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: done ? orderColors[i] : Z.bg, shape: BoxShape.circle),
          child: Icon(orderIcons[i], size: 17, color: done ? Colors.white : Z.hint),
        ),
        const SizedBox(height: 6),
        Text(t, textAlign: TextAlign.center, style: Z.h(11.5, color: done ? Z.ink : Z.hint, w: FontWeight.w700)),
        Text(done ? time : '—', style: Z.t(10.5)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = o.total * .86, fee = o.total * .1, svc = o.total - sub - fee;
    return Page2(
      title: '#${o.id}',
      sub: '${o.time} · ${o.pay}',
      actions: [
        CircleBtn(icon: Icons.print_rounded, onTap: () => toast(context, 'Receipt sent to printer', icon: Icons.print_rounded)),
      ],
      bottom: o.status >= 3
          ? Row(children: [
              Expanded(child: GhostBtn(label: 'Refund', icon: Icons.replay_rounded, color: Z.red, onTap: refund)),
              const SizedBox(width: 10),
              Expanded(child: Btn(label: 'Contact', small: true, dark: true, icon: Icons.chat_rounded, onTap: () => toast(context, 'Chat with ${o.customer} opened', icon: Icons.chat_rounded))),
            ])
          : Row(children: [
              Expanded(
                child: GhostBtn(
                  label: 'Cancel',
                  icon: Icons.close_rounded,
                  color: Z.red,
                  onTap: () async {
                    final ok = await confirm(context, title: 'Cancel order #${o.id}?', body: 'The customer will be refunded ${Z.money(o.total)} and notified.', yes: 'Cancel order');
                    if (ok && mounted) setStatus(4, 'Order cancelled & refunded');
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: o.status == 0
                    ? Btn(label: 'Accept order', small: true, icon: Icons.check_rounded, onTap: () => setStatus(1, 'Sent to ${o.rest} kitchen'))
                    : o.rider.isEmpty
                        ? Btn(label: 'Assign rider', small: true, color: Z.yellowDeep, icon: Icons.electric_scooter_rounded, onTap: assign)
                        : o.status == 1
                            ? Btn(label: 'Mark picked up', small: true, dark: true, icon: Icons.shopping_bag_rounded, onTap: () => setStatus(2, '${o.rider} is on the way'))
                            : Btn(label: 'Mark delivered', small: true, icon: Icons.check_circle_rounded, onTap: () => setStatus(3, 'Order delivered')),
              ),
            ]),
      children: [
        Box(
          child: Column(children: [
            Row(children: [
              StatusPill(o.status),
              const Spacer(),
              Text(Z.money(o.total), style: Z.h(22)),
            ]),
            const SizedBox(height: 16),
            o.status == 4
                ? Row(children: [
                    const Icon(Icons.cancel_rounded, color: Z.red),
                    const SizedBox(width: 8),
                    Expanded(child: Text('This order was cancelled and the customer was refunded.', style: Z.t(13, color: Z.red, w: FontWeight.w600))),
                  ])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    step(0, 'Placed', '7:40'),
                    step(1, 'Kitchen', '7:42'),
                    step(2, 'On the way', '7:55'),
                    step(3, 'Delivered', '8:09'),
                  ]),
          ]),
        ),
        if (o.status == 2) ...[
          const SizedBox(height: 14),
          ClipRRect(borderRadius: BorderRadius.circular(24), child: const SizedBox(height: 190, child: _MovingMap())),
        ],
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.storefront_rounded, title: o.rest, sub: 'Restaurant · ${o.area}', color: Z.green, trailing: _call(o.rest)),
            RowItem(icon: Icons.person_rounded, title: o.customer, sub: 'Customer · House 14, ${o.area}', color: Z.blue, trailing: _call(o.customer)),
            RowItem(
              icon: Icons.electric_scooter_rounded,
              title: o.rider.isEmpty ? 'No rider yet' : o.rider,
              sub: o.rider.isEmpty ? 'Tap to assign the nearest rider' : 'Rider · ETA 12 min',
              color: Z.yellowDeep,
              last: true,
              onTap: o.status < 3 ? assign : null,
              trailing: o.rider.isEmpty ? const Tag('Assign', color: Z.ink, bg: Z.yellow) : _call(o.rider),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Items', style: Z.h(16)),
            const SizedBox(height: 8),
            for (final it in o.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  const Icon(Icons.circle, size: 7, color: Z.green),
                  const SizedBox(width: 10),
                  Expanded(child: Text(it, style: Z.t(14, color: Z.ink, w: FontWeight.w600))),
                ]),
              ),
            const Divider(height: 22),
            _line('Subtotal', Z.money(sub)),
            _line('Delivery fee', Z.money(fee)),
            _line('Service fee', Z.money(svc)),
            _line('Zingo commission (18%)', Z.money(o.total * .18), c: Z.greenDeep),
            const SizedBox(height: 4),
            _line('Total paid', Z.money(o.total), bold: true),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.history_rounded, title: 'Activity log', sub: 'All changes on this order', color: Z.sub, onTap: () => toast(context, 'Activity log opened')),
            RowItem(icon: Icons.flag_rounded, title: 'Flag for review', sub: 'Mark as suspicious', color: Z.orange, last: true, onTap: () => toast(context, 'Order flagged', icon: Icons.flag_rounded, color: Z.orange)),
          ]),
        ),
      ],
    );
  }

  Widget _call(String who) => Row(mainAxisSize: MainAxisSize.min, children: [
        CircleBtn(icon: Icons.chat_bubble_rounded, size: 36, bg: Z.blueSoft, fg: Z.blue, onTap: () => toast(context, 'Chat with $who', icon: Icons.chat_rounded)),
        const SizedBox(width: 6),
        CircleBtn(icon: Icons.call_rounded, size: 36, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => toast(context, 'Calling $who…', icon: Icons.call_rounded)),
      ]);

  Widget _line(String a, String b, {Color? c, bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Text(a, style: bold ? Z.h(15) : Z.t(13.5)),
          const Spacer(),
          Text(b, style: bold ? Z.h(17) : Z.h(13.5, color: c ?? Z.ink, w: FontWeight.w700)),
        ]),
      );
}

class _MovingMap extends StatefulWidget {
  const _MovingMap();
  @override
  State<_MovingMap> createState() => _MovingMapState();
}

class _MovingMapState extends State<_MovingMap> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: c, builder: (_, __) => LiveMap(progress: c.value));
}

class _RefundSheet extends StatefulWidget {
  final AOrder o;
  const _RefundSheet({required this.o});
  @override
  State<_RefundSheet> createState() => _RefundSheetState();
}

class _RefundSheetState extends State<_RefundSheet> {
  int pct = 2;
  int reason = 0;
  static const pcts = [.25, .5, 1.0];
  static const reasons = ['Item missing', 'Food quality', 'Late delivery', 'Wrong order', 'Other'];
  @override
  Widget build(BuildContext context) {
    final amt = widget.o.total * pcts[pct];
    return ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 16, 20, 20), children: [
      Text('Issue refund', style: Z.h(22)),
      Text('#${widget.o.id} · ${widget.o.customer}', style: Z.t(13.5)),
      const SizedBox(height: 16),
      Center(child: Text(Z.money(amt), style: Z.h(40, color: Z.red, w: FontWeight.w900))),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ZChip(i == 2 ? 'Full' : '${(pcts[i] * 100).round()}%', on: pct == i, color: Z.red, onTap: () => setState(() => pct = i))),
      ]),
      const SizedBox(height: 16),
      Text('Reason', style: Z.h(15)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < reasons.length; i++) ZChip(reasons[i], on: reason == i, onTap: () => setState(() => reason = i)),
      ]),
      const SizedBox(height: 14),
      const ZField(hint: 'Internal note (optional)', icon: Icons.edit_note_rounded, lines: 2),
      const SizedBox(height: 16),
      SlideToAct(
        label: 'Slide to refund ${Z.money(amt)}',
        color: Z.red,
        icon: Icons.replay_rounded,
        onDone: () {
          toast(context, '${Z.money(amt)} refunded to ${widget.o.customer}', icon: Icons.replay_rounded, color: Z.red);
          Navigator.pop(context);
        },
      ),
    ]);
  }
}
