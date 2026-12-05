import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

class Attachment {
  Attachment(this.id, this.name, this.file, this.isImage);
  final String id;
  final String name;
  final String file; // file name inside the media folder
  final bool isImage;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'file': file, 'isImage': isImage};

  factory Attachment.fromJson(Map<String, dynamic> j) =>
      Attachment(j['id'], j['name'], j['file'], j['isImage'] ?? false);
}

class Person {
  Person({
    required this.id,
    required this.name,
    this.about = '',
    this.photo,
    List<String>? pages,
    List<Attachment>? attachments,
  })  : pages = pages ?? [''],
        attachments = attachments ?? [];

  final String id;
  String name;
  String about;
  String? photo;
  final List<String> pages;
  final List<Attachment> attachments;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'about': about,
        'photo': photo,
        'pages': pages,
        'attachments': [for (final a in attachments) a.toJson()],
      };

  factory Person.fromJson(Map<String, dynamic> j) => Person(
        id: j['id'],
        name: j['name'],
        about: j['about'] ?? '',
        photo: j['photo'],
        pages: List<String>.from(j['pages'] ?? ['']),
        attachments: [
          for (final a in (j['attachments'] ?? []) as List)
            Attachment.fromJson(Map<String, dynamic>.from(a)),
        ],
      );
}

/// Everything stays on the device: one JSON file plus a media folder.
class Store extends ChangeNotifier {
  late Directory _root;
  final List<Person> people = [];
  String? language; // null = follow the system
  String theme = 'system';
  Future<void> _queue = Future.value();

  File get _db => File('${_root.path}/folio.json');
  Directory get _media => Directory('${_root.path}/media');
  File media(String name) => File('${_media.path}/$name');

  Future<void> load() async {
    _root = await getApplicationDocumentsDirectory();
    await _media.create(recursive: true);
    if (!await _db.exists()) return;
    try {
      final j = jsonDecode(await _db.readAsString()) as Map<String, dynamic>;
      language = j['language'];
      theme = j['theme'] ?? 'system';
      people.addAll([
        for (final p in j['people'] as List)
          Person.fromJson(Map<String, dynamic>.from(p)),
      ]);
    } catch (e) {
      // Keep the unreadable file instead of overwriting the user's data.
      await _db.copy('${_db.path}.broken-${newId()}');
      debugPrint('Could not read data: $e');
    }
  }

  /// Saves are chained so two writes never overlap.
  Future<void> save() {
    notifyListeners();
    final data = jsonEncode({
      'language': language,
      'theme': theme,
      'people': [for (final p in people) p.toJson()],
    });
    return _queue = _queue.then((_) async {
      final tmp = File('${_db.path}.tmp');
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(_db.path);
    }).catchError((Object e) {
      debugPrint('Save failed: $e');
    });
  }

  Future<String> _write(Uint8List bytes, String originalName) async {
    final dot = originalName.lastIndexOf('.');
    final ext = dot < 0 ? '' : originalName.substring(dot);
    final name = '${newId()}$ext';
    await media(name).writeAsBytes(bytes, flush: true);
    return name;
  }

  Future<void> attach(
      Person p, Uint8List bytes, String name, bool isImage) async {
    final file = await _write(bytes, name);
    p.attachments.add(Attachment(newId(), name, file, isImage));
    await save();
  }

  Future<void> setPhoto(Person p, Uint8List bytes, String name) async {
    final old = p.photo;
    p.photo = await _write(bytes, name);
    await save();
    await _delete(old);
  }

  Future<void> _delete(String? name) async {
    if (name == null) return;
    final f = media(name);
    if (await f.exists()) await f.delete();
  }

  Future<void> removeAttachment(Person p, Attachment a) async {
    p.attachments.remove(a);
    await save();
    await _delete(a.file);
  }

  Future<void> removePerson(Person p) async {
    people.remove(p);
    await save();
    await _delete(p.photo);
    for (final a in p.attachments) {
      await _delete(a.file);
    }
  }
}

final store = Store();
