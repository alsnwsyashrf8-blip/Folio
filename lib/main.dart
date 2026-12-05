import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'glass.dart';
import 'screens/home.dart';
import 'store.dart';
import 'strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([store.load(), GlassShader.load()]);
  runApp(const FolioApp());
}

class FolioApp extends StatelessWidget {
  const FolioApp({super.key});

  ThemeData _theme(Brightness b) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'ReadexPro',
      colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CE7), brightness: b),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'Folio',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: switch (store.theme) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        locale: store.language == null ? null : Locale(store.language!),
        supportedLocales: [for (final c in languageNames.keys) Locale(c)],
        localeResolutionCallback: (device, supported) {
          for (final l in supported) {
            if (l.languageCode == device?.languageCode) return l;
          }
          return const Locale('en');
        },
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeScreen(),
      ),
    );
  }
}
