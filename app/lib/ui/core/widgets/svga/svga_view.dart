import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:papo/ui/core/theme/papo_tokens.dart';
import 'package:papo/ui/core/widgets/papo_icon.dart';
import 'package:papo/ui/core/widgets/svga/svga_movie.dart';

/// An animated icon from `assets/svga/` («Rive للشخصية وSVGA للأيقونات»).
///
/// Loops quietly next to the content it decorates. With "reduce motion", in
/// tests, or when the file cannot be read, it shows the still [fallback] icon
/// instead («مدد الحركة»، «tokens تقليل الحركة»).
class SvgaIcon extends StatefulWidget {
  const new(
    this.name, {
    required this.fallback,
    this.size = 24,
    this.semanticLabel,
    this.playing = true,
    super.key,
  });

  /// File name without extension, e.g. `flame`.
  final String name;
  final PapoIconData fallback;
  final double size;
  final String? semanticLabel;
  final bool playing;

  /// Off in widget tests so frames stay deterministic.
  static bool enabled = true;

  @override
  State<SvgaIcon> createState() => _SvgaIconState();
}

class _SvgaIconState extends State<SvgaIcon>
    with SingleTickerProviderStateMixin {
  static final Map<String, Future<SvgaMovie?>> _cache = {};

  late final AnimationController _ctrl = AnimationController(vsync: this);
  SvgaMovie? _movie;

  @override
  void initState() {
    super.initState();
    if (!SvgaIcon.enabled) return;
    unawaited(_load());
  }

  Future<void> _load() async {
    final movie = await _cache.putIfAbsent(widget.name, () async {
      try {
        final data = await rootBundle.load('assets/svga/${widget.name}.svga');
        return SvgaMovie.decode(data.buffer.asUint8List());
      } on Object {
        return null;
      }
    });
    if (!mounted || movie == null) return;
    setState(() => _movie = movie);
    _ctrl.duration = movie.duration;
    _sync();
  }

  void _sync() {
    if (_movie == null) return;
    if (widget.playing && !context.motion.reduced) {
      if (!_ctrl.isAnimating) _ctrl.repeat();
    } else {
      _ctrl.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SvgaIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movie = _movie;
    final Widget child;
    if (movie == null || context.motion.reduced) {
      child = PapoIcon(widget.fallback, size: widget.size);
    } else {
      child = RepaintBoundary(
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _SvgaPainter(movie, _ctrl),
        ),
      );
    }
    final sized = SizedBox.square(dimension: widget.size, child: child);
    if (widget.semanticLabel == null) return ExcludeSemantics(child: sized);
    return Semantics(label: widget.semanticLabel, image: true, child: sized);
  }
}

class _SvgaPainter extends CustomPainter {
  new(this.movie, this.progress) : super(repaint: progress);

  final SvgaMovie movie;
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = (progress.value * movie.frames).floor().clamp(
      0,
      movie.frames - 1,
    );
    final scale = size.width / movie.width;
    canvas
      ..save()
      ..scale(scale, size.height / movie.height);
    for (final sprite in movie.sprites) {
      if (frame >= sprite.frames.length) continue;
      final f = sprite.frames[frame];
      if (f.alpha <= 0 || f.shapes.isEmpty) continue;
      canvas
        ..save()
        ..transform(_matrix(f.transform));
      for (final s in f.shapes) {
        if (s.transform != null) {
          canvas
            ..save()
            ..transform(_matrix(s.transform!));
        }
        if (s.fill case final fill?) {
          canvas.drawPath(
            s.path,
            Paint()..color = fill.withValues(alpha: fill.a * f.alpha),
          );
        }
        if (s.stroke case final stroke? when s.strokeWidth > 0) {
          canvas.drawPath(
            s.path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s.strokeWidth
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = stroke.withValues(alpha: stroke.a * f.alpha),
          );
        }
        if (s.transform != null) canvas.restore();
      }
      canvas.restore();
    }
    canvas.restore();
  }

  static Float64List _matrix(List<double> t) => Float64List.fromList([
    t[0], t[1], 0, 0, //
    t[2], t[3], 0, 0, //
    0, 0, 1, 0, //
    t[4], t[5], 0, 1, //
  ]);

  @override
  bool shouldRepaint(_SvgaPainter old) =>
      old.movie != movie || old.progress != progress;
}
