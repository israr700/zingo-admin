import 'package:flutter/material.dart';
import '../kit/kit.dart';
import '../kit/zmap.dart';
import '../data.dart';
import '../widgets.dart';

const riderStates = ['Offline', 'Idle', 'On trip'];
const riderColors = [Z.hint, Z.blue, Z.green];

class FleetTab extends StatefulWidget {
  const FleetTab({super.key});
  @override
  State<FleetTab> createState() => _FleetTabState();
}

class _FleetTabState extends State<FleetTab> {
  final s = AStore.i;
  int seg = 0;
  int filter = -1;
  bool zones = true;
  static const segs = ['Live map', 'Riders', 'Applications'];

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
    final pending = s.applicants.where((a) => a.state == 0).length;
    return ListView(
      padding: EdgeInsets.fromLTRB(18, pad.top + 12, 18, 120 + pad.bottom),
      physics: const BouncingScrollPhysics(),
      children: [
        TabTitle('Fleet', '${s.onlineRiders} online · ${s.riders.where((r) => r.status == 2).length} on trips', actions: [
          CircleBtn(icon: Icons.person_add_alt_1_rounded, onTap: () => toast(context, 'Invite link for new riders copied', icon: Icons.link_rounded)),
        ]),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: LayoutBuilder(builder: (_, box) {
            final w = box.maxWidth / 3;
            return Stack(children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                left: w * seg,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(16))),
              ),
              Row(children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => seg = i),
                      child: SizedBox(
                        height: 42,
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Flexible(child: Text(segs[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.h(13, color: seg == i ? Z.lime : Z.sub, w: FontWeight.w700))),
                          if (i == 2 && pending > 0) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(9)),
                              child: Text('$pending', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ]),
                      ),
                    ),
                  ),
              ]),
            ]);
          }),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.06, 0), end: Offset.zero).animate(a), child: c)),
          child: KeyedSubtree(key: ValueKey(seg), child: seg == 0 ? map() : (seg == 1 ? ridersList() : apps())),
        ),
      ],
    );
  }

  Widget map() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 400,
            child: Stack(children: [
              Positioned.fill(child: FleetMap(riders: 9, zones: zones, onTapRider: (i) => go(context, RiderDetail(r: s.riders[i % s.riders.length])))),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(color: Z.ink, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Z.lime, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('LIVE', style: Z.h(12, color: Colors.white)),
                  ]),
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Column(children: [
                  CircleBtn(icon: Icons.local_fire_department_rounded, size: 42, fg: zones ? Z.orange : Z.hint, onTap: () => setState(() => zones = !zones)),
                  const SizedBox(height: 8),
                  CircleBtn(icon: Icons.layers_rounded, size: 42, onTap: () => toast(context, 'Map layers: traffic, zones, restaurants', icon: Icons.layers_rounded)),
                ]),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Row(children: [
                  for (var i = 2; i >= 0; i--) ...[
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: Z.shadow(.08, 12, 4)),
                        child: Column(children: [
                          Text('${s.riders.where((r) => r.status == i).length}', style: Z.h(18, color: riderColors[i])),
                          Text(riderStates[i], style: Z.t(11.5, w: FontWeight.w700)),
                        ]),
                      ),
                    ),
                    if (i > 0) const SizedBox(width: 8),
                  ],
                ]),
              ),
            ]),
          ),
        ),
        head('Zones', sub: 'Demand vs riders right now'),
        for (final z in const [('Green Avenue', 2.3, 42, 14), ('Park Street', 1.6, 28, 15), ('Main Blvd', 1.1, 19, 17), ('Riverside', .8, 9, 11)])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Box(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                IconTile(Icons.location_on_rounded, color: z.$2 > 2 ? Z.red : (z.$2 > 1.2 ? Z.orange : Z.green)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(z.$1, style: Z.h(15)),
                    Text('${z.$3} orders · ${z.$4} riders', style: Z.t(12.5)),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(value: (z.$2 / 2.5).clamp(0.0, 1.0).toDouble(), minHeight: 6, color: z.$2 > 2 ? Z.red : (z.$2 > 1.2 ? Z.orange : Z.green), backgroundColor: Z.bg),
                    ),
                  ]),
                ),
                const SizedBox(width: 12),
                Column(children: [
                  Text('${z.$2}x', style: Z.h(18)),
                  Text('demand', style: Z.t(11)),
                ]),
              ]),
            ),
          ),
      ]);

  Widget ridersList() {
    final list = s.riders.where((r) {
      if (filter == 3) return r.blocked;
      if (filter >= 0) return r.status == filter && !r.blocked;
      return true;
    }).toList();
    return Column(children: [
      SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in const [(-1, 'All'), (2, 'On trip'), (1, 'Idle'), (0, 'Offline'), (3, 'Blocked')])
            Padding(padding: const EdgeInsets.only(right: 8), child: ZChip(f.$2, on: filter == f.$1, onTap: () => setState(() => filter = f.$1))),
        ]),
      ),
      const SizedBox(height: 12),
      if (list.isEmpty) const EmptyState(image: Img.stEmpty, title: 'No riders', sub: 'Nobody matches this filter right now.'),
      for (var i = 0; i < list.length; i++)
        Reveal(
          delay: i * 60,
          child: Padding(padding: const EdgeInsets.only(bottom: 10), child: RiderTile(r: list[i])),
        ),
    ]);
  }

  Widget apps() {
    if (s.applicants.isEmpty) return const EmptyState(image: Img.stSuccess, title: 'All reviewed', sub: 'No rider applications waiting.');
    return Column(children: [
      for (final a in s.applicants)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 400),
            opacity: a.state == 0 ? 1.0 : .6,
            child: Box(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Avatar(a.name, size: 48, color: Z.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a.name, style: Z.h(16)),
                      Text('${a.vehicle} · ${a.city} · applied ${a.applied}', style: Z.t(12.5)),
                    ]),
                  ),
                  if (a.state == 1) const Tag('Approved', icon: Icons.verified_rounded),
                  if (a.state == 2) const Tag('Rejected', color: Z.red, bg: Z.redSoft, icon: Icons.block_rounded),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  for (final d in const [Img.docId, Img.docLicense, Img.docReg, Img.docSelfie])
                    Expanded(
                      child: Tap(
                        onTap: () => showDialog(
                          context: context,
                          builder: (c) => Dialog(
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Image.asset(d, height: 180),
                                const SizedBox(height: 10),
                                Text('Document preview · ${a.name}', style: Z.h(15)),
                                const SizedBox(height: 14),
                                Btn(label: 'Looks good', small: true, onTap: () => Navigator.pop(c)),
                              ]),
                            ),
                          ),
                        ),
                        child: Container(
                          height: 64,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(14)),
                          child: Image.asset(d),
                        ),
                      ),
                    ),
                ]),
                if (a.state == 0) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: GhostBtn(
                        label: 'Reject',
                        icon: Icons.close_rounded,
                        color: Z.red,
                        onTap: () {
                          setState(() => a.state = 2);
                          s.ping();
                          toast(context, '${a.name} rejected', icon: Icons.block_rounded, color: Z.red);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Btn(
                        label: 'Approve',
                        small: true,
                        icon: Icons.check_rounded,
                        onTap: () {
                          setState(() => a.state = 1);
                          s.riders.add(ARider(a.name, a.vehicle, 'Green Avenue', '+1 415 555 0199', 5.0, 0, 0, 0));
                          s.ping();
                          toast(context, '${a.name} approved & added to fleet', icon: Icons.verified_rounded);
                        },
                      ),
                    ),
                  ]),
                ],
              ]),
            ),
          ),
        ),
    ]);
  }
}

class RiderTile extends StatelessWidget {
  final ARider r;
  const RiderTile({super.key, required this.r});
  @override
  Widget build(BuildContext context) {
    final c = r.blocked ? Z.red : riderColors[r.status];
    return Box(
      padding: const EdgeInsets.all(12),
      onTap: () => go(context, RiderDetail(r: r)),
      child: Row(children: [
        Stack(clipBehavior: Clip.none, children: [
          Avatar(r.name, size: 48, color: Z.yellowDeep),
          Positioned(right: 0, bottom: 0, child: Container(width: 13, height: 13, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.name, style: Z.h(15)),
            const SizedBox(height: 2),
            Text('${r.vehicle} · ${r.zone}', style: Z.t(12.5)),
            const SizedBox(height: 5),
            Tag(r.blocked ? 'Blocked' : riderStates[r.status], color: c, bg: c.withValues(alpha: .12)),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('★ ${r.rating}', style: Z.h(14)),
          const SizedBox(height: 3),
          Text('${r.trips} trips', style: Z.t(11.5)),
        ]),
      ]),
    );
  }
}

class RiderDetail extends StatefulWidget {
  final ARider r;
  const RiderDetail({super.key, required this.r});
  @override
  State<RiderDetail> createState() => _RiderDetailState();
}

class _RiderDetailState extends State<RiderDetail> {
  ARider get r => widget.r;
  @override
  Widget build(BuildContext context) {
    final c = r.blocked ? Z.red : riderColors[r.status];
    return Page2(
      title: r.name,
      sub: '${r.vehicle} · ${r.zone}',
      actions: [CircleBtn(icon: Icons.call_rounded, bg: Z.greenSoft, fg: Z.greenDeep, onTap: () => toast(context, 'Calling ${r.phone}…', icon: Icons.call_rounded))],
      bottom: Row(children: [
        Expanded(child: GhostBtn(label: 'Message', icon: Icons.chat_rounded, onTap: () => toast(context, 'Message sent to ${r.name}', icon: Icons.chat_rounded))),
        const SizedBox(width: 10),
        Expanded(
          child: Btn(
            label: r.blocked ? 'Unblock' : 'Block',
            small: true,
            color: r.blocked ? Z.green : Z.red,
            icon: r.blocked ? Icons.lock_open_rounded : Icons.block_rounded,
            onTap: () async {
              if (!r.blocked) {
                final ok = await confirm(context, title: 'Block ${r.name}?', body: 'They will be logged out and cannot receive orders until unblocked.', yes: 'Block', image: Img.adShield);
                if (!ok) return;
              }
              setState(() {
                r.blocked = !r.blocked;
                if (r.blocked) r.status = 0;
              });
              AStore.i.ping();
              if (context.mounted) toast(context, r.blocked ? '${r.name} blocked' : '${r.name} unblocked', icon: Icons.shield_rounded, color: r.blocked ? Z.red : Z.green);
            },
          ),
        ),
      ]),
      children: [
        Box(
          gradient: Z.gradDark,
          child: Row(children: [
            Avatar(r.name, size: 70, color: Z.lime),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.name, style: Z.h(20, color: Colors.white)),
                Text(r.phone, style: Z.t(13, color: Colors.white60)),
                const SizedBox(height: 8),
                Tag(r.blocked ? 'Blocked' : riderStates[r.status], color: c, bg: Colors.white),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        GridView.count(padding: EdgeInsets.zero, 
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _s('★ ${r.rating}', 'Rating', Z.yellowDeep),
            _s('${r.trips}', 'Total trips', Z.blue),
            _s(Z.money(r.earnings), 'This week', Z.green),
            _s('96%', 'Acceptance', Z.orange),
          ],
        ),
        const SizedBox(height: 14),
        Box(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Trips this week', style: Z.h(15.5)),
            const SizedBox(height: 12),
            const Bars(values: [8.0, 12.0, 6.0, 14.0, 11.0, 16.0, 9.0], labels: ['M', 'T', 'W', 'T', 'F', 'S', 'S'], highlight: 5, height: 130, color: Z.ink, dim: Z.line),
          ]),
        ),
        const SizedBox(height: 14),
        Box(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            RowItem(icon: Icons.folder_shared_rounded, title: 'Documents', sub: '4 of 4 verified', color: Z.blue, trailing: const Icon(Icons.verified_rounded, color: Z.green), onTap: () => toast(context, 'Documents opened')),
            RowItem(icon: Icons.account_balance_rounded, title: 'Payout account', sub: 'City Bank •••• 4821', color: Z.green, onTap: () => toast(context, 'Payout details opened')),
            RowItem(icon: Icons.report_rounded, title: 'Complaints', sub: '1 in last 30 days', color: Z.orange, last: true, onTap: () => toast(context, 'Complaints opened')),
          ]),
        ),
      ],
    );
  }

  Widget _s(String v, String l, Color c) => Box(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          FittedBox(child: Text(v, style: Z.h(19, color: c))),
          Text(l, style: Z.t(12)),
        ]),
      );
}
