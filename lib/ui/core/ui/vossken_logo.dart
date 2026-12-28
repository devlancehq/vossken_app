import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

class VosskenLogo extends StatelessWidget {
  const VosskenLogo({super.key, this.height = 64});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/vossken_logo.svg',
      height: height,
      semanticsLabel: 'Vossken',
    );
  }
}
