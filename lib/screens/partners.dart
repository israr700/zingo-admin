import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../data.dart';
import '../widgets.dart';

class PartnersTab extends StatefulWidget {
  const PartnersTab({super.key});
  @override
  State<PartnersTab> createState() => _PartnersTabState();
}

class _PartnersTabState extends State<PartnersTab> {
  final s = AStore.i;
  int seg = 0;
  String q = '';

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
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 120 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        TabTitle('Partners', '${s.rests.where((r) => r.state == 1).length} restaurants · ${s.customers.length} customers', actions: [
          CircleBtn(icon: Icons.add_business_rounded, onTap: () => go(context, const AddRestaurant())),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _seg(0, Icons.storefront_rounded, 'Restaurants')),
          const SizedBox(width: 10),
          Expanded(child: _seg(1, Icons.people_alt_rounded, 'Customers')),
        ]),
        const SizedBox(height: 12),
        ZField(hint: seg == 0 ? 'Search restaurants or cuisine' : 'Search customers by name or email', icon: Icons.search_rounded, onChanged: (v) => setState(() => q = v.toLowerCase())),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          child: KeyedSubtree(key: ValueKey(seg), child: seg == 0 ? rests() : customers()),
        ),
      ],
    );
  }

  Widget _seg(int i, IconData ic, String l) => Tap(
        onTap: () => setState(() => seg = i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 320),
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: seg == i ? Z.ink : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: seg == i ? Z.glow(Z.ink, .2) : null,
          ),
          child: Row(children: [
            Icon(ic, color: seg == i ? Z.lime : Z.sub),
            const SizedBox(width: 10),
            Expanded(child: Text(l, style: Z.h(14.5, color: seg == i ? Colors.white : Z.ink))),
          ]),
        ),
      );

  Widget rests() {
    final pending = s.rests.where((r) => r.state == 0).toList();
    final list = s.rests.where((r) => r.state != 0 && ('${r.name} ${r.cuisine}').toLowerCase().contains(q)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (pending.isNotEmpty) ...[
        Text('Join requests', style: Z.h(16)),
        const SizedBox(height: 10),
        for (final r in pending)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              color: Z.yellowSoft,
              shadow: const [],
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Container(width: 50, height: 50, padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Image.asset(r.img)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.name, style: Z.h(15)),
                    Text('${r.cuisine} · ${r.area}', style: Z.t(12)),
                  ]),
                ),
                CircleBtn(
                  icon: Icons.close_rounded,
                  size: 38,
                  fg: Z.red,
                  onTap: () {
                    s.rests.remove(r);
                    s.ping();
                    toast(context, '${r.name} request declined', icon: Icons.close_rounded, color: Z.red);
                  },
                ),
                const SizedBox(width: 6),
                CircleBtn(
                  icon: Icons.check_rounded,
                  size: 38,
                  bg: Z.green,
                  fg: Colors.white,
                  onTap: () {
                    r.state = 1;
                    s.ping();
                    toast(context, '${r.name} is now live on Zingo 🎉');
                  },
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
      ],
      Text('All restaurants', style: Z.h(16)),
      const SizedBox(height: 10),
      for (var i = 0; i < list.length; i++)
        Reveal(
          delay: i * 50,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(12),
              onTap: () => go(context, RestDetail(r: list[i])),
              child: Row(children: [
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: list[i].state == 2 ? Z.redSoft : Z.yellowSoft, borderRadius: BorderRadius.circular(18)),
                  child: Image.asset(list[i].img),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(list[i].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(15)),
                    Text(list[i].cuisine, style: Z.t(12)),
                    const SizedBox(height: 5),
                    Row(children: [
                      Tag('★ ${list[i].rating}', color: Z.ink, bg: Z.yellowSoft),
                      const SizedBox(width: 6),
                      list[i].state == 2
                          ? const Tag('Suspended', color: Z.red, bg: Z.redSoft)
                          : Tag(list[i].open ? 'Open' : 'Closed', color: list[i].open ? Z.greenDeep : Z.sub, bg: list[i].open ? Z.greenSoft : Z.bg),
                    ]),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(Z.compact(list[i].revenue), style: Z.h(15, color: Z.greenDeep)),
                  Text('${list[i].orders} orders', style: Z.t(11.5)),
                ]),
              ]),
            ),
          ),
        ),
    ]);
  }

  Widget customers() {
    final list = s.customers.where((c) => ('${c.name} ${c.email}').toLowerCase().contains(q)).toList();
    final tierColor = {'Pro': Z.ink, 'Gold': Z.yellowDeep, 'Silver': Z.blue, 'New': Z.green};
    return Column(children: [
      Row(children: [
        Expanded(child: _mini('${s.customers.length}', 'Total', Z.blue)),
        const SizedBox(width: 10),
        Expanded(child: _mini('${s.customers.where((c) => c.tier == 'Pro').length}', 'Pro members', Z.ink)),
        const SizedBox(width: 10),
        Expanded(child: _mini('${s.customers.where((c) => c.blocked).length}', 'Blocked', Z.red)),
      ]),
      const SizedBox(height: 12),
      for (final c in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Box(
            padding: const EdgeInsets.all(12),
            onTap: () => go(context, CustomerDetail(c: c)),
            child: Row(children: [
              Avatar(c.name, size: 46, color: tierColor[c.tier] ?? Z.green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(15))),
                    const SizedBox(width: 6),
                    Tag(c.blocked ? 'Blocked' : c.tier, color: c.blocked ? Z.red : Colors.white, bg: c.blocked ? Z.redSoft : (tierColor[c.tier] ?? Z.green)),
                  ]),
                  Text(c.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(Z.money(c.spent), style: Z.h(14.5)),
                Text('${c.orders} orders', style: Z.t(11.5)),
              ]),
            ]),
          ),
        ),
    ]);
  }

  Widget _mini(String v, String l, Color c) => Box(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Text(v, style: Z.h(20, color: c)),
          Text(l, style: Z.t(11.5)),
        ]),
      );
}

// ───────────────────────── restaurant detail ─────────────────────────
class RestDetail extends StatefulWidget {
  final ARest r;
  const RestDetail({super.key, required this.r});
  @override
  State<RestDetail> createState() => _RestDetailState();
}

class _RestDetailState extends State<RestDetail> {
  ARest get r => widget.r;
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: r.name,
      sub: '${r.cuisine} · ${r.area}',
      actions: [CircleBtn(icon: Icons.call_rounded, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => toast(context, 'Calling ${r.name}…', icon: Icons.call_rounded))],
      bottom: Row(children: [
        Expanded(
          child: GhostBtn(
            label: r.state == 2 ? 'Reactivate' : 'Suspend',
            icon: r.state == 2 ? Icons.play_arrow_rounded : Icons.pause_rounded,
            color: r.state == 2 ? Z.green : Z.red,
            onTap: () async {
              if (r.state != 2) {
                final ok = await confirm(context, title: 'Suspend ${r.name}?', body: 'The restaurant will be hidden from customers until reactivated.', yes: 'Suspend', image: Img.adStore);
                if (!ok) return;
              }
              setState(() => r.state = r.state == 2 ? 1 : 2);
              AStore.i.ping();
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Btn(label: 'Save', small: true, dark: true, icon: Icons.save_rounded, onTap: () => toast(context, 'Restaurant settings saved'))),
      ]),
      children: [
        Container(
          height: 170,
          decoration: BoxDecoration(gradient: Z.gradSun, borderRadius: BorderRadius.circular(28)),
          child: Stack(children: [
            Positioned(right: -10, bottom: -10, child: Floaty(child: Image.asset(r.img, height: 170))),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tag('★ ${r.rating} · ${r.orders} orders', color: Z.ink, bg: Colors.white),
                const Spacer(),
                Text('Revenue', style: Z.t(13, color: Z.ink, w: FontWeight.w700)),
                CountUp(value: r.revenue, prefix: '\$', style: Z.h(30)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.storefront_rounded, title: 'Accepting orders', sub: r.open ? 'Open now · closes 11 PM' : 'Closed', trailing: ZSwitch(r.open, (v) {
              setState(() => r.open = v);
              AStore.i.ping();
            })),
            RowItem(icon: Icons.restaurant_menu_rounded, title: 'Menu', sub: '42 items · 6 categories', color: Z.orange, onTap: () => toast(context, 'Menu manager opened')),
            RowItem(icon: Icons.account_balance_rounded, title: 'Payouts', sub: 'Weekly · next Monday', color: Z.blue, last: true, onTap: () => toast(context, 'Payout history opened')),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('Commission', style: Z.h(15.5)),
              const Spacer(),
              Text('${r.commission.round()}%', style: Z.h(22, color: Z.greenDeep)),
            ]),
            Slider(value: r.commission, min: 5, max: 35, divisions: 30, activeColor: Z.green, inactiveColor: Z.greenSoft, onChanged: (v) => setState(() => r.commission = v)),
            Text('Zingo earns ~${Z.money(r.revenue * r.commission / 100)} from this restaurant so far.', style: Z.t(12.5)),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Orders this week', style: Z.h(15.5)),
            const SizedBox(height: 12),
            const Bars(values: [42.0, 58.0, 51.0, 66.0, 74.0, 92.0, 61.0], labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'], highlight: 5, height: 120, color: Z.orange, dim: Z.orangeSoft),
          ]),
        ),
      ],
    );
  }
}

// ───────────────────────── customer detail ─────────────────────────
class CustomerDetail extends StatefulWidget {
  final ACustomer c;
  const CustomerDetail({super.key, required this.c});
  @override
  State<CustomerDetail> createState() => _CustomerDetailState();
}

class _CustomerDetailState extends State<CustomerDetail> {
  ACustomer get c => widget.c;
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: c.name,
      sub: 'Member since ${c.joined}',
      bottom: Row(children: [
        Expanded(
          child: GhostBtn(
            label: c.blocked ? 'Unblock' : 'Block',
            icon: Icons.block_rounded,
            color: c.blocked ? Z.green : Z.red,
            onTap: () {
              setState(() => c.blocked = !c.blocked);
              AStore.i.ping();
              toast(context, c.blocked ? '${c.name} blocked' : '${c.name} unblocked', icon: Icons.shield_rounded, color: c.blocked ? Z.red : Z.green);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Btn(
            label: 'Add credit',
            small: true,
            icon: Icons.card_giftcard_rounded,
            onTap: () => toast(context, '\$10 wallet credit sent to ${c.name}', icon: Icons.card_giftcard_rounded),
          ),
        ),
      ]),
      children: [
        Box(
          child: Row(children: [
            Avatar(c.name, size: 66, color: Z.blue),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name, style: Z.h(19)),
                Text(c.email, style: Z.t(12.5)),
                const SizedBox(height: 6),
                Tag('${c.tier} member', color: Z.ink, bg: Z.yellowSoft, icon: Icons.workspace_premium_rounded),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _s('${c.orders}', 'Orders')),
          const SizedBox(width: 10),
          Expanded(child: _s(Z.money(c.spent), 'Lifetime spend')),
          const SizedBox(width: 10),
          Expanded(child: _s(c.orders == 0 ? '—' : Z.money(c.spent / c.orders), 'Avg order')),
        ]),
        head('Recent orders'),
        for (final o in AStore.i.orders.take(3))
          Padding(padding: const EdgeInsets.only(bottom: 10), child: OrderTile(o: o, onTap: () => toast(context, 'Order #${o.id}'))),
        const SizedBox(height: 4),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.location_on_rounded, title: 'Saved addresses', sub: 'Home, Office', color: Z.blue, onTap: () => toast(context, 'Addresses opened')),
            RowItem(icon: Icons.support_agent_rounded, title: 'Support tickets', sub: '1 open', color: Z.orange, last: true, onTap: () => toast(context, 'Tickets opened')),
          ]),
        ),
      ],
    );
  }

  Widget _s(String v, String l) => Box(
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          FittedBox(child: Text(v, style: Z.h(17))),
          Text(l, textAlign: TextAlign.center, style: Z.t(11.5)),
        ]),
      );
}

// ───────────────────────── add restaurant ─────────────────────────
class AddRestaurant extends StatefulWidget {
  const AddRestaurant({super.key});
  @override
  State<AddRestaurant> createState() => _AddRestaurantState();
}

class _AddRestaurantState extends State<AddRestaurant> {
  int cat = 0;
  static const cats = [(Img.catBurger, 'Burgers'), (Img.catPizza, 'Pizza'), (Img.catBiryani, 'Desi'), (Img.catSushi, 'Sushi'), (Img.catSalad, 'Healthy'), (Img.catDonut, 'Dessert')];
  @override
  Widget build(BuildContext context) {
    return Page2(
      title: 'Add restaurant',
      bottom: Btn(
        label: 'Create & invite owner',
        dark: true,
        icon: Icons.send_rounded,
        onTap: () {
          toast(context, 'Invite sent to the restaurant owner', icon: Icons.mail_rounded);
          Navigator.pop(context);
        },
      ),
      children: [
        const ZField(label: 'Restaurant name', hint: 'e.g. Smoky Grill', icon: Icons.storefront_rounded),
        const SizedBox(height: 14),
        Text('Cuisine', style: Z.h(15)),
        const SizedBox(height: 10),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (var i = 0; i < cats.length; i++)
              Tap(
                onTap: () => setState(() => cat = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  decoration: BoxDecoration(color: cat == i ? Z.ink : Colors.white, borderRadius: BorderRadius.circular(22)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Image.asset(cats[i].$1, height: 52),
                    const SizedBox(height: 6),
                    Text(cats[i].$2, style: Z.h(13, color: cat == i ? Z.lime : Z.ink)),
                  ]),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const ZField(label: 'Owner email', hint: 'owner@restaurant.com', icon: Icons.mail_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Phone', hint: '+1 415 555 0000', icon: Icons.phone_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Address', hint: '12 Main Blvd', icon: Icons.location_on_rounded),
        const SizedBox(height: 14),
        const ZField(label: 'Commission %', hint: '18', icon: Icons.percent_rounded, keyboard: TextInputType.number),
      ],
    );
  }
}
