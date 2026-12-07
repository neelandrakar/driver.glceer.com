import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';

String _hexColor(Color c) {
  final rgb = c.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

/// Exact GLCEER drop/wave symbol from Main.dc.html.
class GlceerSymbolMark extends StatelessWidget {
  const GlceerSymbolMark({
    super.key,
    this.width = 53,
    this.height = 25,
    this.color = AppColors.ink,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = _hexColor(color);
    final svg = '''
<svg viewBox="0 0 38 18" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M12.727 16.7409C11.4434 16.6527 10.248 16.4861 9.07227 16.0942C12.4918 16.4078 15.8428 16.1628 19.1154 15.2026C21.0358 14.6342 23.1424 13.7426 24.6122 12.4002C25.6704 11.44 26.4836 10.0486 25.4058 8.91201C24.4652 7.92238 22.9955 7.62843 21.6433 7.28549C22.9269 7.16791 24.2006 7.10912 25.5038 7.12871C26.807 7.14831 28.5804 7.50105 29.5896 8.44169C30.5989 9.38233 30.5401 10.3524 29.9718 11.3126C29.4035 12.2728 29.1487 12.4198 28.5804 12.8607C26.4444 14.5167 23.3482 15.5357 20.7027 16.1236C18.0572 16.7115 15.4509 16.9467 12.7368 16.7507L12.727 16.7409Z" fill="$hex"/>
  <path d="M16.6079 6.05035C12.1889 7.97083 7.84834 10.2636 4.03685 13.2031C2.55732 14.3495 1.24437 15.6037 0 17.0245C0.558496 15.9761 1.32275 15.1628 2.07721 14.281C2.94925 13.3599 3.84088 12.5173 4.8207 11.704C7.17226 9.76392 9.71979 8.07861 12.4241 6.64805C16.7745 4.34544 21.3796 2.59153 26.1611 1.42553C28.1599 0.935612 30.149 0.543678 32.187 0.279123C33.8429 0.0635593 35.44 -0.0540215 37.0763 0.0243653C35.3126 0.298719 33.4804 0.543678 31.7461 0.984604L28.0718 1.92524C24.1623 3.05205 20.341 4.42382 16.5981 6.05035H16.6079Z" fill="$hex"/>
</svg>
''';
    return SvgPicture.string(svg, width: width, height: height, fit: BoxFit.fill);
  }
}

/// Full GLCEER symbol + wordmark lockup from Main.dc.html.
class GlceerLogoLockup extends StatelessWidget {
  const GlceerLogoLockup({
    super.key,
    this.width = 200,
    this.height = 25,
    this.color = AppColors.ink,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = _hexColor(color);
    final sx = width / 200;
    final sy = height / 25;

    final wordmarkSvg = '''
<svg viewBox="0 0 111 8" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M8.88575 4.69848H5.12742V3.43674H10.4428V6.57767C10.4428 7.3562 9.87901 7.94681 9.10051 8.0005H1.85232C1.02012 8.0005 0 7.32935 0 6.47029V1.50385C0 0.671639 0.99327 0.0273438 1.82547 0.0273438H10.2817V1.26224H2.25499C1.87916 1.26224 1.53017 1.69177 1.53017 2.01392V6.09446C1.53017 6.33607 1.82547 6.7119 2.12077 6.7119H8.88575L8.91259 4.72533L8.88575 4.69848Z" fill="$hex"/>
  <path d="M30.1736 6.68506L30.2273 8.0005H20.8047V0.054191L22.3617 0.0273438V6.68506H30.1736Z" fill="$hex"/>
  <path d="M41.9318 6.68506H49.9585V8.0005H41.5291C40.6164 7.97365 39.8379 7.11459 39.8379 6.30922V1.77231C39.8379 0.805867 40.7238 0.0273438 41.7171 0.0273438H49.9585V1.2354H42.254C41.8781 1.2354 41.4218 1.58439 41.3949 1.90654V6.01392C41.3949 6.22869 41.6365 6.68506 41.9318 6.68506Z" fill="$hex"/>
  <path d="M68.7777 4.56425H61.2343L61.1806 6.68506H69.6636L69.6368 8.0005H59.6504V0.0273438H69.6099L69.6636 1.26224L61.2074 1.2354L61.1806 3.32936L68.7509 3.3562L68.7777 4.56425Z" fill="$hex"/>
  <path d="M88.9648 4.56376H81.4481V6.68457H89.8775L89.9044 8H79.918L79.9448 0H89.8507L89.8775 1.26175L81.4481 1.2349V3.3557H88.9379L88.9648 4.56376Z" fill="$hex"/>
  <path d="M101.717 4.80537V7.97315H100.16V3.54363H108.106C108.321 3.54363 108.697 3.38255 108.804 3.22147C108.992 2.87248 108.992 1.90604 108.804 1.55705C108.616 1.20806 108.267 1.2349 107.999 1.2349H100.187V0L108.751 0.0536945C109.985 0.0536945 110.603 1.20805 110.496 2.28188C110.388 3.3557 110.522 3.46309 110.281 3.91946C109.771 4.80537 108.777 4.91275 107.838 4.83221L110.683 8H108.751L106.012 4.85906H101.69L101.717 4.80537Z" fill="$hex"/>
</svg>
''';

    return Semantics(
      label: 'GLCEER',
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: GlceerSymbolMark(
                width: 53 * sx,
                height: 25 * sy,
                color: color,
              ),
            ),
            Positioned(
              left: 45.5 * sx,
              top: 12.4 * sy,
              child: SvgPicture.string(
                wordmarkSvg,
                width: 154.5 * sx,
                height: 11 * sy,
                fit: BoxFit.fill,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Water jar outline vector icon matching Main.dc.html line 139.
class WaterJarIcon extends StatelessWidget {
  const WaterJarIcon({
    super.key,
    this.width = 40,
    this.height = 50,
    this.color = AppColors.paper,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final hex = _hexColor(color);
    final svg = '''
<svg viewBox="0 0 40 50" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="8.2" y="1" width="23.6" height="6.8" rx="2.6" stroke="$hex" stroke-width="1.85" stroke-linejoin="round"/>
  <rect x="1" y="7.8" width="38" height="41.2" rx="13" stroke="$hex" stroke-width="1.85" stroke-linejoin="round"/>
</svg>
''';
    return SvgPicture.string(svg, width: width, height: height);
  }
}

/// Pulsing live status dot for "New Jar Required" vs hollow circle for "New Jar Not Required".
class NewJarStatusDot extends StatefulWidget {
  const NewJarStatusDot({
    super.key,
    required this.active,
    this.size = 10,
    this.activeColor = AppColors.statusGreenBright,
    this.inactiveBorderColor = AppColors.captionLight,
    this.pulse = true,
  });

  final bool active;
  final double size;
  final Color activeColor;
  final Color inactiveBorderColor;
  final bool pulse;

  @override
  State<NewJarStatusDot> createState() => _NewJarStatusDotState();
}

class _NewJarStatusDotState extends State<NewJarStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.active && widget.pulse) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant NewJarStatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && widget.pulse) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.active ? widget.activeColor : Colors.transparent,
        border: Border.all(
          color: widget.active ? widget.activeColor : widget.inactiveBorderColor,
          width: 2,
        ),
      ),
    );

    if (!widget.active || !widget.pulse) return dot;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.activeColor.withValues(alpha: 0.55 * (1 - t)),
                spreadRadius: 8 * t,
                blurRadius: 0,
              ),
            ],
          ),
          child: child,
        );
      },
      child: dot,
    );
  }
}
