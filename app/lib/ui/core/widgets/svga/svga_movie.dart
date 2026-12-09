import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';
import 'dart:ui';

import 'package:path_parsing/path_parsing.dart';

/// A decoded SVGA 2.x movie («Rive للشخصية وSVGA للأيقونات»).
///
/// Papo reads only what its own files use: vector shapes (path, rect,
/// ellipse) with fill/stroke, per-frame alpha and transform. Bitmap images
/// and audio are refused, so an SVGA file can never bring a second sound
/// player or heavy bitmaps into the app.
class SvgaMovie {
  const new({
    required this.width,
    required this.height,
    required this.fps,
    required this.frames,
    required this.sprites,
  });

  /// Decodes zlib-compressed protobuf bytes (the SVGA 2.x file format).
  factory decode(Uint8List bytes) {
    final raw = Uint8List.fromList(ZLibDecoder().convert(bytes));
    return _MovieReader(raw).read();
  }

  final double width;
  final double height;
  final int fps;
  final int frames;
  final List<SvgaSprite> sprites;

  Duration get duration => Duration(
    microseconds: (frames * 1000000 / (fps <= 0 ? 20 : fps)).round(),
  );
}

class SvgaSprite {
  const new(this.frames);
  final List<SvgaFrame> frames;
}

class SvgaFrame {
  const new({
    required this.alpha,
    required this.transform,
    required this.shapes,
  });

  final double alpha;

  /// 2D affine matrix a, b, c, d, tx, ty.
  final List<double> transform;
  final List<SvgaShape> shapes;
}

class SvgaShape {
  const new({
    required this.path,
    this.fill,
    this.stroke,
    this.strokeWidth = 0,
    this.transform,
  });

  final Path path;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final List<double>? transform;
}

/// Thrown for files that are not Papo-safe SVGA (bitmaps, audio, bad bytes).
class SvgaFormatException implements Exception {
  const new(this.message);
  final String message;
  @override
  String toString() => 'SvgaFormatException: $message';
}

// ---------------------------------------------------------------------------
// Minimal protobuf reading (wire types 0, 2, 5).

class _Pb {
  new(this.b, [this.pos = 0, int? end]) : end = end ?? b.length;

  final Uint8List b;
  int pos;
  final int end;

  bool get more => pos < end;

  int varint() {
    var shift = 0;
    var result = 0;
    while (true) {
      if (pos >= end) throw const SvgaFormatException('truncated varint');
      final byte = b[pos++];
      result |= (byte & 0x7f) << shift;
      if (byte & 0x80 == 0) return result;
      shift += 7;
      if (shift > 63) throw const SvgaFormatException('varint too long');
    }
  }

  (int field, int wire) tag() {
    final t = varint();
    return (t >> 3, t & 7);
  }

  double f32() {
    if (pos + 4 > end) throw const SvgaFormatException('truncated float');
    final v = ByteData.sublistView(
      b,
      pos,
      pos + 4,
    ).getFloat32(0, Endian.little);
    pos += 4;
    return v;
  }

  _Pb sub() {
    final len = varint();
    if (pos + len > end) throw const SvgaFormatException('truncated message');
    final r = _Pb(b, pos, pos + len);
    pos += len;
    return r;
  }

  String str() {
    final s = sub();
    return String.fromCharCodes(b, s.pos, s.end);
  }

  void skip(int wire) {
    switch (wire) {
      case 0:
        varint();
      case 1:
        pos += 8;
      case 2:
        final n = varint();
        pos += n;
      case 5:
        pos += 4;
      default:
        throw SvgaFormatException('wire type $wire');
    }
  }
}

class _MovieReader {
  new(this.bytes);
  final Uint8List bytes;

  SvgaMovie read() {
    final pb = _Pb(bytes);
    var w = 0.0;
    var h = 0.0;
    var fps = 20;
    var frames = 0;
    final sprites = <SvgaSprite>[];
    while (pb.more) {
      final (f, wire) = pb.tag();
      switch (f) {
        case 2:
          final p = pb.sub();
          while (p.more) {
            final (pf, pw) = p.tag();
            switch (pf) {
              case 1:
                w = p.f32();
              case 2:
                h = p.f32();
              case 3:
                fps = p.varint();
              case 4:
                frames = p.varint();
              default:
                p.skip(pw);
            }
          }
        case 3:
          throw const SvgaFormatException('bitmap images are not allowed');
        case 4:
          sprites.add(_sprite(pb.sub()));
        case 5:
          throw const SvgaFormatException('audio is not allowed');
        default:
          pb.skip(wire);
      }
    }
    if (frames <= 0 || w <= 0 || h <= 0) {
      throw const SvgaFormatException('missing movie params');
    }
    return SvgaMovie(
      width: w,
      height: h,
      fps: fps,
      frames: frames,
      sprites: sprites,
    );
  }

  SvgaSprite _sprite(_Pb p) {
    final frames = <SvgaFrame>[];
    while (p.more) {
      final (f, wire) = p.tag();
      if (f == 2) {
        frames.add(_frame(p.sub(), frames.isEmpty ? null : frames.last));
      } else {
        p.skip(wire);
      }
    }
    return SvgaSprite(frames);
  }

  SvgaFrame _frame(_Pb p, SvgaFrame? previous) {
    var alpha = 0.0;
    var transform = const [1.0, 0.0, 0.0, 1.0, 0.0, 0.0];
    final shapes = <SvgaShape>[];
    var keep = false;
    while (p.more) {
      final (f, wire) = p.tag();
      switch (f) {
        case 1:
          alpha = p.f32();
        case 3:
          transform = _transform(p.sub());
        case 5:
          final s = _shape(p.sub());
          if (s == null) {
            keep = true;
          } else {
            shapes.add(s);
          }
        default:
          p.skip(wire);
      }
    }
    // ShapeType.KEEP reuses the previous frame's shapes.
    return SvgaFrame(
      alpha: alpha,
      transform: transform,
      shapes: keep && shapes.isEmpty ? previous?.shapes ?? const [] : shapes,
    );
  }

  List<double> _transform(_Pb p) {
    final t = [1.0, 0.0, 0.0, 1.0, 0.0, 0.0];
    while (p.more) {
      final (f, wire) = p.tag();
      if (f >= 1 && f <= 6 && wire == 5) {
        t[f - 1] = p.f32();
      } else {
        p.skip(wire);
      }
    }
    return t;
  }

  SvgaShape? _shape(_Pb p) {
    var type = 0;
    Path? path;
    Color? fill;
    Color? stroke;
    var strokeWidth = 0.0;
    List<double>? transform;
    while (p.more) {
      final (f, wire) = p.tag();
      switch (f) {
        case 1:
          type = p.varint();
        case 2:
          final a = p.sub();
          while (a.more) {
            final (af, aw) = a.tag();
            if (af == 1) {
              final proxy = _PathProxy();
              writeSvgPathDataToPath(a.str(), proxy);
              path = proxy.path;
            } else {
              a.skip(aw);
            }
          }
        case 3:
          final r = _floats(p.sub(), 5);
          path = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(r[0], r[1], r[2], r[3]),
                Radius.circular(r[4]),
              ),
            );
        case 4:
          final e = _floats(p.sub(), 4);
          path = Path()
            ..addOval(
              Rect.fromCenter(
                center: Offset(e[0], e[1]),
                width: e[2] * 2,
                height: e[3] * 2,
              ),
            );
        case 10:
          final st = p.sub();
          while (st.more) {
            final (sf, sw) = st.tag();
            switch (sf) {
              case 1:
                fill = _color(st.sub());
              case 2:
                stroke = _color(st.sub());
              case 3:
                strokeWidth = st.f32();
              default:
                st.skip(sw);
            }
          }
        case 11:
          transform = _transform(p.sub());
        default:
          p.skip(wire);
      }
    }
    if (type == 3) return null;
    return SvgaShape(
      path: path ?? Path(),
      fill: fill,
      stroke: stroke,
      strokeWidth: strokeWidth,
      transform: transform,
    );
  }

  List<double> _floats(_Pb p, int n) {
    final v = List<double>.filled(n, 0);
    while (p.more) {
      final (f, wire) = p.tag();
      if (f >= 1 && f <= n && wire == 5) {
        v[f - 1] = p.f32();
      } else {
        p.skip(wire);
      }
    }
    return v;
  }

  Color _color(_Pb p) {
    final v = _floats(p, 4);
    return Color.from(alpha: v[3], red: v[0], green: v[1], blue: v[2]);
  }
}

class _PathProxy extends PathProxy {
  final Path path = Path();

  @override
  void close() => path.close();

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
}
