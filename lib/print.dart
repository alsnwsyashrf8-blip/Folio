import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'store.dart';

// A4 drawn by Flutter's own text engine, so every script is shaped correctly.
const _w = 1240.0, _h = 1754.0, _margin = 100.0, _line = 56.0;
const _rows = 27; // ruled lines per sheet
const _top = 160.0;
const _ink = Color(0xFF1B1D2A);

TextPainter _layout(String text, TextDirection dir, {double size = 30}) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
          fontFamily: 'ReadexPro',
          fontSize: size,
          height: _line / size,
          color: _ink),
    ),
    textDirection: dir,
    textAlign: TextAlign.start,
  )..layout(minWidth: _w - _margin * 2, maxWidth: _w - _margin * 2);
}

TextDirection _directionOf(String text, TextDirection fallback) {
  final m = RegExp(r'[A-Za-zÀ-ɏЀ-ӿ]|[֐-ࣿ]')
      .firstMatch(text);
  if (m == null) return fallback;
  final c = m.group(0)!.codeUnitAt(0);
  return c >= 0x0590 && c <= 0x08FF ? TextDirection.rtl : TextDirection.ltr;
}

Future<Uint8List> _sheet(
    String title, TextPainter body, int first, TextDirection dir) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(const Rect.fromLTWH(0, 0, _w, _h),
      Paint()..color = const Color(0xFFFFFFFF));
  final head = _layout(title, dir, size: 36);
  head.paint(canvas, const Offset(_margin, 60));
  head.dispose();
  final rule = Paint()
    ..color = const Color(0x405A6FB5)
    ..strokeWidth = 2;
  for (var i = 1; i <= _rows; i++) {
    final y = _top + i * _line;
    canvas.drawLine(Offset(_margin, y), Offset(_w - _margin, y), rule);
  }
  canvas.save();
  canvas.clipRect(const Rect.fromLTWH(0, _top, _w, _rows * _line));
  body.paint(canvas, Offset(_margin, _top - first * _line));
  canvas.restore();
  final picture = recorder.endRecording();
  final image = await picture.toImage(_w.toInt(), _h.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();
  return data!.buffer.asUint8List();
}

Future<void> printNotebook(Person person, TextDirection fallback) async {
  final doc = pw.Document();
  for (final text in person.pages) {
    final dir = _directionOf(text, fallback);
    final body = _layout(text, dir);
    // A long notebook page continues on further sheets.
    final lines = math.max(body.computeLineMetrics().length, 1);
    for (var first = 0; first < lines; first += _rows) {
      final image =
          pw.MemoryImage(await _sheet(person.name, body, first, dir));
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(image, fit: pw.BoxFit.contain),
      ));
    }
    body.dispose();
  }
  final bytes = await doc.save();
  await Printing.layoutPdf(name: person.name, onLayout: (_) async => bytes);
}
