import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Darna logo (a house sheltering a family), [size] pixels tall.
///
/// The app icons (Android, Windows, web) are made from the same file,
/// `assets/images/logo.svg`.
class DarnaLogo extends StatelessWidget {
  const DarnaLogo({super.key, this.size = 40});

  static const asset = 'assets/images/logo.svg';

  /// The logo's own proportions (355 × 380).
  static const _aspectRatio = 355 / 380;

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      height: size,
      width: size * _aspectRatio,
      fit: BoxFit.contain,
      semanticsLabel: 'Darna',
    );
  }
}
