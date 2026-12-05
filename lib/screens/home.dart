import 'package:flutter/material.dart';

import '../glass.dart';
import '../store.dart';
import '../strings.dart';
import 'person.dart';
import 'settings.dart';

class Avatar extends StatelessWidget {
  const Avatar(this.person, {super.key, this.size = 54});
  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = person.photo;
    final initial = person.name.characters.isEmpty
        ? '?'
        : person.name.characters.first.toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundImage: photo == null
          ? null
          : ResizeImage(FileImage(store.media(photo)), width: 400),
      child: photo == null
          ? Text(initial, style: TextStyle(fontSize: size * .4))
          : null,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  Future<void> _add() async {
    final person = await editPerson(context);
    if (person != null && mounted) {
      Navigator.push(context, glassRoute(PersonScreen(person)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Aurora(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final q = _query.trim().toLowerCase();
              final list = store.people
                  .where((p) =>
                      q.isEmpty ||
                      p.name.toLowerCase().contains(q) ||
                      p.about.toLowerCase().contains(q) ||
                      p.pages.any((t) => t.toLowerCase().contains(q)))
                  .toList();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        const FolioLogo(size: 46),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Folio',
                              style: TextStyle(
                                  fontSize: 32, fontWeight: FontWeight.w700)),
                        ),
                        GlassButton(
                          Icons.tune_rounded,
                          tr(context, 'settings'),
                          () => Navigator.push(
                              context, glassRoute(const SettingsScreen())),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Glass(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          icon: const Icon(Icons.search_rounded),
                          hintText: tr(context, 'search'),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: store.people.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(tr(context, 'empty'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 18)),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final p = list[i];
                              return Glass(
                                key: ValueKey(p.id),
                                label: p.name,
                                onTap: () => Navigator.push(
                                    context, glassRoute(PersonScreen(p))),
                                child: Row(
                                  children: [
                                    Avatar(p),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(p.name,
                                              style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600)),
                                          if (p.about.isNotEmpty)
                                            Text(p.about,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: GlassButton(
          Icons.person_add_alt_1_rounded, tr(context, 'add'), _add,
          size: 66),
    );
  }
}
