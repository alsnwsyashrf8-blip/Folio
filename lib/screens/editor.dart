import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../glass.dart';
import '../store.dart';
import '../strings.dart';
import 'notebook.dart';
import 'person.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen(this.person, this.page, {super.key});
  final Person person;
  final int page;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen>
    with WidgetsBindingObserver {
  late final _text =
      TextEditingController(text: widget.person.pages[widget.page]);
  final _scroll = ScrollController();
  Timer? _timer;
  Uint8List? _pasted; // waiting for the user's check mark
  String _pastedName = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _persist() {
    _timer?.cancel();
    if (widget.person.pages[widget.page] == _text.text) return;
    widget.person.pages[widget.page] = _text.text;
    store.save();
  }

  void _changed(String _) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 600), _persist);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _persist();
  }

  @override
  void deactivate() {
    // Saving notifies listeners, so run it after the current frame.
    final text = _text.text;
    _timer?.cancel();
    Future.microtask(() {
      if (widget.person.pages[widget.page] == text) return;
      widget.person.pages[widget.page] = text;
      store.save();
    });
    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _inserted(KeyboardInsertedContent content) {
    final data = content.data;
    if (data == null || data.isEmpty) {
      showFailure(context);
      return;
    }
    final ext = content.mimeType.split('/').last;
    setState(() {
      _pasted = data;
      _pastedName = 'pasted-${newId()}.$ext';
    });
  }

  Future<void> _accept() async {
    final data = _pasted;
    if (data == null) return;
    setState(() => _pasted = null);
    try {
      await store.attach(widget.person, data, _pastedName, true);
    } catch (e) {
      debugPrint('$e');
      if (mounted) showFailure(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pasted = _pasted;
    return GlassPage(
      title: '${tr(context, 'notebook')} ${widget.page + 1}',
      actions: [
        GlassButton(Icons.check_rounded, tr(context, 'save'),
            () => Navigator.pop(context),
            size: 46),
      ],
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              decoration: BoxDecoration(
                color: paperColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ClipRect(
                child: CustomPaint(
                  painter: RuledPainter(_scroll),
                  child: TextField(
                    controller: _text,
                    scrollController: _scroll,
                    autofocus: true,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: paperStyle,
                    strutStyle: const StrutStyle(
                        fontSize: 17,
                        height: lineHeight / 17,
                        forceStrutHeight: true),
                    cursorColor: inkColor,
                    onChanged: _changed,
                    contentInsertionConfiguration:
                        ContentInsertionConfiguration(
                      allowedMimeTypes: const [
                        'image/png',
                        'image/jpeg',
                        'image/gif',
                        'image/webp',
                      ],
                      onContentInserted: _inserted,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: tr(context, 'write'),
                      hintStyle: paperStyle.copyWith(color: Colors.black38),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (pasted == null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(tr(context, 'pasteHint'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Glass(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(pasted,
                          width: 64, height: 64, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(tr(context, 'addImage'))),
                    GlassButton(Icons.close_rounded, tr(context, 'cancel'),
                        () => setState(() => _pasted = null),
                        size: 44),
                    const SizedBox(width: 8),
                    GlassButton(
                        Icons.check_rounded, tr(context, 'addImage'), _accept,
                        size: 44),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
