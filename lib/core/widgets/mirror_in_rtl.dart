import 'package:flutter/widgets.dart';

/// Flips [child] horizontally in right-to-left languages (Arabic), so back
/// arrows and chevrons point the way the layout reads.
class MirrorInRtl extends StatelessWidget {
  const MirrorInRtl({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality.of(context) == TextDirection.rtl
        ? Transform.flip(flipX: true, child: child)
        : child;
  }
}
