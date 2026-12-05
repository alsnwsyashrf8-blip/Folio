import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../glass.dart';
import '../print.dart';
import '../store.dart';
import '../strings.dart';
import 'editor.dart';
import 'person.dart';

const paperColor = Color(0xFFF8F4EC);
const inkColor = Color(0xFF1B1D2A);
const lineHeight = 32.0;
const paperStyle = TextStyle(
  fontFamily: 'ReadexPro',
  fontSize: 17,
  height: lineHeight / 17,
  color: inkColor,
);

class RuledPainter extends CustomPainter {
  RuledPainter([this.scroll]) : super(repaint: scroll);
  final ScrollController? scroll;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = const Color(0x335A6FB5);
    final s = scroll;
    final offset = s != null && s.hasClients ? s.offset : 0.0;
    for (var y = lineHeight - offset % lineHeight;
        y < size.height;
        y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(RuledPainter old) => old.scroll != scroll;
}

class NotebookScreen extends StatefulWidget {
  const NotebookScreen(this.person, {super.key});
  final Person person;

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 650));
  int _index = 0;
  int _direction = 0; // 1 forward, -1 backward, 0 at rest
  double _width = 1;

  Person get p => widget.person;
  bool get _rtl => Directionality.of(context) == TextDirection.rtl;
  bool get _busy => _flip.isAnimating || _direction != 0;

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  bool _canTurn(int d) => d > 0 ? _index < p.pages.length - 1 : _index > 0;

  Future<void> _settle(bool complete) async {
    final d = _direction;
    try {
      if (complete) {
        await _flip.animateTo(1, curve: Curves.easeInOut).orCancel;
      } else {
        await _flip.animateBack(0, curve: Curves.easeOut).orCancel;
      }
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    setState(() {
      if (complete) _index += d;
      _direction = 0;
      _flip.value = 0;
    });
  }

  void _turn(int d) {
    if (_busy || !_canTurn(d)) return;
    setState(() => _direction = d);
    _settle(true);
  }

  void _dragUpdate(DragUpdateDetails e) {
    if (_flip.isAnimating) return;
    // Pulling the page towards the spine side turns forward.
    final forward = (_rtl ? e.delta.dx : -e.delta.dx) / _width;
    if (_direction == 0) {
      final d = forward > 0 ? 1 : -1;
      if (forward == 0 || !_canTurn(d)) return;
      setState(() => _direction = d);
    }
    _flip.value += forward * _direction;
  }

  void _dragEnd(DragEndDetails e) {
    if (_direction == 0 || _flip.isAnimating) return;
    final v = e.primaryVelocity ?? 0;
    final speed = (_rtl ? v : -v) * _direction;
    _settle(speed > 300 || (speed > -300 && _flip.value > .4));
  }

  Future<void> _edit() async {
    if (_busy) return;
    await Navigator.push(context, glassRoute(EditorScreen(p, _index)));
    if (mounted) setState(() {});
  }

  void _newPage() {
    if (_busy) return;
    p.pages.insert(_index + 1, '');
    store.save();
    _turn(1);
  }

  Future<void> _deletePage() async {
    if (_busy || !await confirmDelete(context) || !mounted) return;
    setState(() {
      p.pages.removeAt(_index);
      if (p.pages.isEmpty) p.pages.add('');
      _index = math.min(_index, p.pages.length - 1);
    });
    await store.save();
  }

  Widget _sheet(int i) {
    final text = p.pages[i];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(blurRadius: 18, color: Color(0x40000000))],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: CustomPaint(
                    painter: RuledPainter(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                          minHeight: box.maxHeight,
                          minWidth: box.maxWidth),
                      child: Text(
                        text.isEmpty ? tr(context, 'write') : text,
                        style: text.isEmpty
                            ? paperStyle.copyWith(color: Colors.black38)
                            : paperStyle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text('${i + 1} / ${p.pages.length}',
                textDirection: TextDirection.ltr,
                style: paperStyle.copyWith(fontSize: 13)),
          ],
        ),
      ),
    );
  }

  /// A page rotating around the spine in 3D, shaded as it lifts.
  Widget _turning(int i, double progress) {
    final angle = progress * math.pi;
    final back = angle > math.pi / 2;
    final spine = _rtl ? Alignment.centerRight : Alignment.centerLeft;
    return Transform(
      alignment: spine,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0009)
        ..rotateY(_rtl ? -angle : angle),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (back)
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFE9E3D6),
                borderRadius: BorderRadius.circular(18),
              ),
            )
          else
            _sheet(i),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: spine,
                  end: -spine,
                  colors: [
                    Colors.black.withValues(alpha: 0),
                    Colors.black.withValues(alpha: .28 * math.sin(angle)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassPage(
      title: p.name,
      actions: [
        GlassButton(Icons.print_rounded, tr(context, 'print'), () async {
          try {
            await printNotebook(p, Directionality.of(context));
          } catch (e) {
            debugPrint('$e');
            if (context.mounted) showFailure(context);
          }
        }, size: 46),
        GlassButton(
            Icons.delete_outline_rounded, tr(context, 'deletePage'), _deletePage,
            size: 46),
      ],
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, box) {
                  _width = math.max(box.maxWidth, 1);
                  return GestureDetector(
                    onTap: _edit,
                    onHorizontalDragUpdate: _dragUpdate,
                    onHorizontalDragEnd: _dragEnd,
                    onHorizontalDragCancel: () {
                      if (_direction != 0 && !_flip.isAnimating) {
                        _settle(false);
                      }
                    },
                    child: AnimatedBuilder(
                      animation: _flip,
                      builder: (context, _) {
                        if (_direction == 0) {
                          return SizedBox.expand(child: _sheet(_index));
                        }
                        final forward = _direction > 0;
                        return Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            _sheet(forward ? _index + 1 : _index),
                            _turning(
                              forward ? _index : _index - 1,
                              forward ? _flip.value : 1 - _flip.value,
                            ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GlassButton(Icons.arrow_back_ios_new_rounded,
                    tr(context, 'prev'), _index > 0 ? () => _turn(-1) : null),
                GlassButton(Icons.edit_rounded, tr(context, 'edit'), _edit),
                GlassButton(
                    Icons.note_add_rounded, tr(context, 'newPage'), _newPage),
                GlassButton(
                    Icons.arrow_forward_ios_rounded,
                    tr(context, 'next'),
                    _index < p.pages.length - 1 ? () => _turn(1) : null),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
