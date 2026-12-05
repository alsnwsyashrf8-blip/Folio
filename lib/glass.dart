import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class GlassShader {
  static ui.FragmentProgram? program;

  static ui.FragmentProgram? refraction;

  static Future<void> load() async {
    try {
      if (ui.ImageFilter.isShaderFilterSupported) {
        refraction =
            await ui.FragmentProgram.fromAsset('shaders/refraction.frag');
      }
    } catch (e) {
      debugPrint('Refraction unavailable: $e');
    }
    try {
      program = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
    } catch (e) {
      debugPrint('Glass shader unavailable: $e');
    }
  }
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

/// Animated colour field behind every screen, so the glass has light to bend.
class Aurora extends StatefulWidget {
  const Aurora({super.key, required this.child});
  final Widget child;

  @override
  State<Aurora> createState() => _AuroraState();
}

class _AuroraState extends State<Aurora> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 24));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _AuroraPainter(_c, isDark(context))),
        ),
        widget.child,
      ],
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t, this.dark) : super(repaint: t);
  final Animation<double> t;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xFF0D0F1F) : const Color(0xFFE9ECF8),
    );
    const colors = [Color(0xFFFF7A59), Color(0xFF6C5CE7), Color(0xFF19C3B1)];
    const anchors = [Offset(.15, .12), Offset(.92, .45), Offset(.2, .9)];
    for (var i = 0; i < 3; i++) {
      final a = t.value * math.pi * 2 + i * 2.1;
      final center = Offset(
        size.width * (anchors[i].dx + .14 * math.cos(a)),
        size.height * (anchors[i].dy + .09 * math.sin(a)),
      );
      final radius = size.width * .75;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(center, radius, [
            colors[i].withValues(alpha: dark ? .55 : .45),
            colors[i].withValues(alpha: 0),
          ]),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.dark != dark;
}

/// Liquid glass surface: backdrop blur, a tint and a lit rim from the shader.
class Glass extends StatefulWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 28,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.color,
    this.label,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final String? label;

  @override
  State<Glass> createState() => _GlassState();
}

class _GlassState extends State<Glass> {
  bool _down = false;

  void _press(bool v) {
    if (widget.onTap != null) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    final r = BorderRadius.circular(widget.radius);
    final refracts = GlassShader.refraction != null;
    final body = CustomPaint(
      foregroundPainter: _RimPainter(widget.radius, _down),
      child: ColoredBox(
        color: widget.color ??
            Colors.white.withValues(
                alpha: dark ? .07 : (refracts ? .30 : .42)),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
    Widget glass = ClipRRect(
      borderRadius: r,
      child: refracts
          ? _Refraction(
              radius: widget.radius,
              pixelRatio: MediaQuery.devicePixelRatioOf(context),
              scroll: Scrollable.maybeOf(context)?.position,
              route: ModalRoute.of(context)?.animation,
              child: body,
            )
          : BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: body,
            ),
    );
    if (widget.onTap != null || widget.onLongPress != null) {
      glass = Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: (_) => _press(true),
          onTapUp: (_) => _press(false),
          onTapCancel: () => _press(false),
          child: AnimatedScale(
            scale: _down ? .95 : 1,
            duration: const Duration(milliseconds: 380),
            curve: Curves.easeOutBack,
            child: glass,
          ),
        ),
      );
    }
    return glass;
  }
}

/// Backdrop filter that tells the shader where the glass sits on screen.
class _Refraction extends SingleChildRenderObjectWidget {
  const _Refraction({
    required this.radius,
    required this.pixelRatio,
    required this.scroll,
    required this.route,
    required super.child,
  });
  final double radius;
  final double pixelRatio;
  final Listenable? scroll;
  final Listenable? route;

  @override
  _RenderRefraction createRenderObject(BuildContext context) =>
      _RenderRefraction()
        ..update(radius, pixelRatio, scroll, route);

  @override
  void updateRenderObject(BuildContext context, _RenderRefraction object) =>
      object.update(radius, pixelRatio, scroll, route);
}

class _RenderRefraction extends RenderProxyBox {
  final ui.FragmentShader _shader = GlassShader.refraction!.fragmentShader();
  double _radius = 0;
  double _ratio = 1;
  Listenable? _moves;

  void update(double radius, double ratio, Listenable? a, Listenable? b) {
    _radius = radius;
    _ratio = ratio;
    _moves?.removeListener(markNeedsPaint);
    _moves = Listenable.merge([a, b]);
    if (attached) _moves!.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _moves?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _moves?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final a = localToGlobal(Offset.zero) * _ratio;
    final b = localToGlobal(size.bottomRight(Offset.zero)) * _ratio;
    _shader
      ..setFloat(2, a.dx)
      ..setFloat(3, a.dy)
      ..setFloat(4, b.dx - a.dx)
      ..setFloat(5, b.dy - a.dy)
      ..setFloat(6, _radius * _ratio);
    layer = BackdropFilterLayer(
      filter: ui.ImageFilter.compose(
        outer: ui.ImageFilter.shader(_shader),
        inner: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      ),
    );
    context.pushLayer(layer!, super.paint, offset);
  }
}

class _RimPainter extends CustomPainter {
  _RimPainter(this.radius, this.pressed);
  final double radius;
  final bool pressed;

  @override
  void paint(Canvas canvas, Size size) {
    final program = GlassShader.program;
    if (program == null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            (Offset.zero & size).deflate(.7), Radius.circular(radius)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = Colors.white.withValues(alpha: .4),
      );
      return;
    }
    final shader = program.fragmentShader()
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, radius)
      ..setFloat(3, pressed ? -1.2 : -2.2)
      ..setFloat(4, pressed ? 1.0 : .75);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.radius != radius || old.pressed != pressed;
}

class GlassButton extends StatelessWidget {
  const GlassButton(this.icon, this.label, this.onTap,
      {super.key, this.size = 52});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Opacity(
        opacity: onTap == null ? .35 : 1,
        child: Glass(
          label: label,
          radius: size / 2,
          padding: EdgeInsets.zero,
          onTap: onTap,
          child: SizedBox(width: size, height: size, child: Icon(icon)),
        ),
      ),
    );
  }
}

class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.title, this.actions = const []});
  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          if (Navigator.canPop(context)) ...[
            GlassButton(
              Icons.arrow_back_rounded,
              MaterialLocalizations.of(context).backButtonTooltip,
              () => Navigator.maybePop(context),
              size: 46,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
          ),
          for (final a in actions) ...[const SizedBox(width: 8), a],
        ],
      ),
    );
  }
}

class GlassPage extends StatelessWidget {
  const GlassPage(
      {super.key, required this.title, required this.child, this.actions = const []});
  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Aurora(
        child: SafeArea(
          child: Column(
            children: [
              GlassBar(title: title, actions: actions),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// iOS-like spring-ish transition.
Route<T> glassRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final curve = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween(begin: .93, end: 1.0).animate(curve),
            child: child,
          ),
        );
      },
    );

/// The Folio mark: a sheet with a folded corner carrying an F.
class FolioLogo extends StatelessWidget {
  const FolioLogo({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 100;
    Offset o(double x, double y) => Offset(x * u, y * u);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(24 * u)),
      Paint()
        ..shader = ui.Gradient.linear(o(0, 0), o(100, 100), const [
          Color(0xFFFF7A59),
          Color(0xFF6C5CE7),
          Color(0xFF19C3B1),
        ], const [0, .55, 1]),
    );
    final sheet = Path()
      ..addPolygon(
          [o(26, 18), o(60, 18), o(76, 34), o(76, 82), o(26, 82)], true);
    canvas.drawPath(sheet, Paint()..color = const Color(0xFFF8F4EC));
    final fold = Path()..addPolygon([o(60, 18), o(76, 34), o(60, 34)], true);
    canvas.drawPath(fold, Paint()..color = const Color(0xFFD9D2C5));
    final ink = Paint()..color = const Color(0xFF1B1D2A);
    for (final rect in [
      Rect.fromLTWH(38 * u, 36 * u, 9 * u, 34 * u),
      Rect.fromLTWH(38 * u, 36 * u, 24 * u, 8 * u),
      Rect.fromLTWH(38 * u, 50 * u, 19 * u, 8 * u),
    ]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(2.5 * u)), ink);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => false;
}
