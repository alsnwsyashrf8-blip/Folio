import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';

import '../glass.dart';
import '../store.dart';
import '../strings.dart';
import 'home.dart';
import 'notebook.dart';

void showFailure(BuildContext context) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(tr(context, 'failed'))));
}

Future<bool> confirmDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(tr(context, 'confirmDelete')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(tr(context, 'cancel'))),
        FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(tr(context, 'delete'))),
      ],
    ),
  );
  return ok ?? false;
}

/// Creates a person, or edits [person]. Returns null when cancelled.
Future<Person?> editPerson(BuildContext context, [Person? person]) {
  return showModalBottomSheet<Person>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PersonForm(person),
  );
}

class _PersonForm extends StatefulWidget {
  const _PersonForm(this.person);
  final Person? person;

  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  late final _name = TextEditingController(text: widget.person?.name);
  late final _about = TextEditingController(text: widget.person?.about);

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    var p = widget.person;
    if (p == null) {
      p = Person(id: newId(), name: name);
      store.people.insert(0, p);
    }
    p.name = name;
    p.about = _about.text.trim();
    store.save();
    Navigator.pop(context, p);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: tr(context, 'name')),
          ),
          TextField(
            controller: _about,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: tr(context, 'about')),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: Text(tr(context, 'save'))),
        ],
      ),
    );
  }
}

class PersonScreen extends StatelessWidget {
  const PersonScreen(this.person, {super.key});
  final Person person;

  Future<void> _guard(BuildContext context, Future<void> Function() run) async {
    try {
      await run();
    } catch (e) {
      debugPrint('$e');
      if (context.mounted) showFailure(context);
    }
  }

  Future<void> _photo() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (x == null) return;
    await store.setPhoto(person, await x.readAsBytes(), x.name);
  }

  Future<void> _image(ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, maxWidth: 2400);
    if (x == null) return;
    await store.attach(person, await x.readAsBytes(), x.name, true);
  }

  Future<void> _files() async {
    for (final x in await openFiles()) {
      final lower = x.name.toLowerCase();
      final isImage = ['.png', '.jpg', '.jpeg', '.gif', '.webp']
          .any(lower.endsWith);
      await store.attach(person, await x.readAsBytes(), x.name, isImage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => GlassPage(
        title: person.name,
        actions: [
          GlassButton(Icons.edit_rounded, tr(context, 'edit'),
              () => editPerson(context, person),
              size: 46),
          GlassButton(Icons.delete_outline_rounded, tr(context, 'delete'),
              () async {
            if (!await confirmDelete(context) || !context.mounted) return;
            Navigator.pop(context);
            await store.removePerson(person);
          }, size: 46),
        ],
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: GestureDetector(
                onTap: () => _guard(context, _photo),
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    Avatar(person, size: 120),
                    const CircleAvatar(
                        radius: 17,
                        child: Icon(Icons.photo_camera_rounded, size: 18)),
                  ],
                ),
              ),
            ),
            if (person.about.isNotEmpty) ...[
              const SizedBox(height: 16),
              Glass(child: Text(person.about)),
            ],
            const SizedBox(height: 16),
            Glass(
              label: tr(context, 'notebook'),
              onTap: () => Navigator.push(
                  context, glassRoute(NotebookScreen(person))),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_rounded, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Text(tr(context, 'notebook'),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600))),
                  Text('${person.pages.length}'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(tr(context, 'files'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GlassButton(Icons.image_rounded, tr(context, 'gallery'),
                    () => _guard(context, () => _image(ImageSource.gallery))),
                GlassButton(Icons.photo_camera_rounded, tr(context, 'camera'),
                    () => _guard(context, () => _image(ImageSource.camera))),
                GlassButton(Icons.attach_file_rounded, tr(context, 'file'),
                    () => _guard(context, _files)),
              ],
            ),
            const SizedBox(height: 16),
            if (person.attachments.isEmpty)
              Center(child: Text(tr(context, 'noFiles'))),
            for (final a in person.attachments)
              Padding(
                key: ValueKey(a.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: Glass(
                  radius: 22,
                  padding: const EdgeInsets.all(10),
                  label: a.name,
                  onTap: () => _guard(context, () async {
                    final r = await OpenFilex.open(store.media(a.file).path);
                    if (r.type != ResultType.done && context.mounted) {
                      showFailure(context);
                    }
                  }),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox.square(
                          dimension: 56,
                          child: a.isImage
                              ? Image.file(store.media(a.file),
                                  fit: BoxFit.cover,
                                  cacheWidth: 200,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image_rounded))
                              : const Icon(Icons.description_rounded),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(a.name,
                              maxLines: 2, overflow: TextOverflow.ellipsis)),
                      IconButton(
                        tooltip: tr(context, 'delete'),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () async {
                          if (await confirmDelete(context)) {
                            await store.removeAttachment(person, a);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
