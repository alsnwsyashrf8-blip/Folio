import 'package:flutter/material.dart';

import '../glass.dart';
import '../store.dart';
import '../strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      );

  Widget _choice(String label, bool selected, VoidCallback onTap) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => GlassPage(
        title: tr(context, 'settings'),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Glass(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(tr(context, 'language')),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _choice(tr(context, 'system'), store.language == null, () {
                      store.language = null;
                      store.save();
                    }),
                    for (final e in languageNames.entries)
                      _choice(e.value, store.language == e.key, () {
                        store.language = e.key;
                        store.save();
                      }),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Glass(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _title(tr(context, 'theme')),
                  Wrap(spacing: 8, children: [
                    for (final t in ['system', 'light', 'dark'])
                      _choice(tr(context, t), store.theme == t, () {
                        store.theme = t;
                        store.save();
                      }),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Glass(
              label: tr(context, 'aboutApp'),
              onTap: () =>
                  Navigator.push(context, glassRoute(const AboutScreen())),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded),
                const SizedBox(width: 12),
                Expanded(child: Text(tr(context, 'aboutApp'))),
                const Icon(Icons.chevron_right_rounded),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassPage(
      title: tr(context, 'aboutApp'),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Glass(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const FolioLogo(size: 112),
                const SizedBox(height: 16),
                const Text('Folio',
                    style:
                        TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
                const Text('1.0.0'),
                const SizedBox(height: 12),
                Text(tr(context, 'tagline'), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                const Text(
                  'تم تطويره بواسطة أشرف السنوسي',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
