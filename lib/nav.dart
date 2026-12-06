import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kit/kit.dart';

/// Unique "morph capsule" nav: a floating ink capsule. The active tab grows
/// into a lime pill with its label, a glowing spark slides above it, and the
/// icon does a little hop.
class MorphNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<int> badges;
  const MorphNav({super.key, required this.index, required this.onTap, this.badges = const [0, 0, 0, 0, 0]});

  static const icons = [Icons.space_dashboard_outlined, Icons.receipt_long_outlined, Icons.two_wheeler_outlined, Icons.storefront_outlined, Icons.apps_rounded];
  static const on = [Icons.space_dashboard_rounded, Icons.receipt_long_rounded, Icons.two_wheeler_rounded, Icons.storefront_rounded, Icons.apps_rounded];
  static const labels = ['Overview', 'Orders', 'Fleet', 'Partners', 'More'];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, 12 + bottom),
      child: Container(
        height: 70,
        decoration: BoxDecoration(
          gradient: Z.gradDark,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [BoxShadow(color: Z.ink.withValues(alpha: .35), blurRadius: 30, offset: const Offset(0, 14))],
        ),
        child: LayoutBuilder(builder: (_, box) {
          const pad = 8.0;
          final inner = box.maxWidth - pad * 2;
          final small = inner / 6.4;
          final big = inner - small * 4;
          final left = pad + small * index;
          return Stack(clipBehavior: Clip.none, children: [
            // sliding spark
            AnimatedPositioned(
              duration: const Duration(milliseconds: 520),
              curve: Curves.elasticOut,
              left: left + big / 2 - 16,
              top: -3,
              child: Container(
                width: 32,
                height: 6,
                decoration: BoxDecoration(color: Z.lime, borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(color: Z.lime.withValues(alpha: .8), blurRadius: 14)]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: pad),
              child: Row(children: [
                for (var i = 0; i < 5; i++)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onTap(i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 460),
                      curve: Curves.easeOutBack,
                      width: i == index ? big : small,
                      height: 70,
                      alignment: Alignment.center,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 460),
                        curve: Curves.easeOutCubic,
                        height: 48,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: i == index ? Z.lime : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Stack(clipBehavior: Clip.none, children: [
                            TweenAnimationBuilder<double>(
                              key: ValueKey('hop$i${i == index}'),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 500),
                              builder: (_, t, child) => Transform.translate(offset: Offset(0, i == index ? -6 * (1 - t) * t * 4 : 0.0), child: child),
                              child: Icon(i == index ? on[i] : icons[i], size: 23, color: i == index ? Z.ink : Colors.white60),
                            ),
                            if (badges[i] > 0)
                              Positioned(
                                right: -7,
                                top: -5,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  constraints: const BoxConstraints(minWidth: 16),
                                  decoration: BoxDecoration(color: Z.red, borderRadius: BorderRadius.circular(9), border: Border.all(color: i == index ? Z.lime : Z.ink, width: 1.5)),
                                  child: Text('${badges[i]}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)),
                                ),
                              ),
                          ]),
                          if (i == index)
                            Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 7),
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey('lbl$i'),
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration: const Duration(milliseconds: 420),
                                  builder: (_, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(10 * (1 - t), 0), child: child)),
                                  child: Text(labels[i], maxLines: 1, overflow: TextOverflow.clip, softWrap: false, style: Z.h(13.5, color: Z.ink)),
                                ),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ),
              ]),
            ),
          ]);
        }),
      ),
    );
  }
}
