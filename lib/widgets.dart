import 'package:flutter/material.dart';
import 'kit/kit.dart';
import 'data.dart';

Widget head(String t, {String? action, VoidCallback? onTap, String? sub}) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: Z.h(18)),
            if (sub != null) Text(sub, style: Z.t(12.5)),
          ]),
        ),
        if (action != null)
          Tap(
            onTap: onTap,
            child: Row(children: [
              Text(action, style: Z.h(13.5, color: Z.greenDeep, w: FontWeight.w700)),
              const Icon(Icons.chevron_right_rounded, color: Z.greenDeep, size: 18),
            ]),
          ),
      ]),
    );

/// Big page title used at the top of every tab
class TabTitle extends StatelessWidget {
  final String title;
  final String sub;
  final List<Widget> actions;
  const TabTitle(this.title, this.sub, {super.key, this.actions = const []});
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Z.h(28, w: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(sub, style: Z.t(13)),
        ]),
      ),
      ...actions,
    ]);
  }
}

class StatusPill extends StatelessWidget {
  final int status;
  const StatusPill(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = orderColors[status];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: .13), borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (status < 3) ...[
          _Blink(color: c),
          const SizedBox(width: 5),
        ] else ...[
          Icon(orderIcons[status], size: 12, color: c),
          const SizedBox(width: 4),
        ],
        Text(orderStates[status], style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: c)),
      ]),
    );
  }
}

class _Blink extends StatefulWidget {
  final Color color;
  const _Blink({required this.color});
  @override
  State<_Blink> createState() => _BlinkState();
}

class _BlinkState extends State<_Blink> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: .3, end: 1.0).animate(c),
        child: Container(width: 7, height: 7, decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle)),
      );
}

class OrderTile extends StatelessWidget {
  final AOrder o;
  final VoidCallback onTap;
  const OrderTile({super.key, required this.o, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Box(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 54,
          height: 54,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: orderColors[o.status].withValues(alpha: .1), borderRadius: BorderRadius.circular(17)),
          child: Image.asset(o.restImg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('#${o.id}', style: Z.h(14.5)),
              const SizedBox(width: 6),
              Flexible(child: Text('· ${o.time}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(11.5))),
            ]),
            const SizedBox(height: 2),
            Text('${o.rest} → ${o.customer}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12.5, color: Z.ink, w: FontWeight.w600)),
            const SizedBox(height: 5),
            Row(children: [
              StatusPill(o.status),
              if (o.rider.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(child: Text('🛵 ${o.rider}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(11.5, w: FontWeight.w700))),
              ],
            ]),
          ]),
        ),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(Z.money(o.total), style: Z.h(15.5)),
          const SizedBox(height: 4),
          Text(o.pay, style: Z.t(11)),
        ]),
      ]),
    );
  }
}

/// small KPI card with trend
class Kpi extends StatelessWidget {
  final String label;
  final double value;
  final String prefix, suffix;
  final int decimals;
  final String trend;
  final bool up;
  final String img;
  final Color tint;
  const Kpi({super.key, required this.label, required this.value, this.prefix = '', this.suffix = '', this.decimals = 0, required this.trend, this.up = true, required this.img, required this.tint});
  @override
  Widget build(BuildContext context) {
    return Box(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 42, height: 42, padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: tint.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: Image.asset(img)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(color: up ? Z.greenSoft : Z.redSoft, borderRadius: BorderRadius.circular(20)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded, size: 11, color: up ? Z.greenDeep : Z.red),
              Text(trend, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: up ? Z.greenDeep : Z.red)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        FittedBox(child: CountUp(value: value, prefix: prefix, suffix: suffix, decimals: decimals, style: Z.h(22))),
        const SizedBox(height: 2),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: Z.t(12, w: FontWeight.w600)),
      ]),
    );
  }
}
