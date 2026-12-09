import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_theme.dart';
import 'data/app_store.dart';
import 'pages/app_shell.dart';
import 'core/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.initialize();
  runApp(CampusLifeApp(store: store));
  ReminderService.attach(store);
}

class CampusLifeApp extends StatefulWidget {
  const CampusLifeApp({required this.store, super.key});
  final AppStore store;
  @override
  State<CampusLifeApp> createState() => _CampusLifeAppState();
}

class _CampusLifeAppState extends State<CampusLifeApp> {
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.store.darkMode;
    widget.store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    if (mounted && _darkMode != widget.store.darkMode) {
      setState(() => _darkMode = widget.store.darkMode);
    }
  }

  @override
  void didUpdateWidget(covariant CampusLifeApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.removeListener(_onStoreChanged);
      _darkMode = widget.store.darkMode;
      widget.store.addListener(_onStoreChanged);
    }
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: '403110241', debugShowCheckedModeBanner: false,
    theme: buildTheme(), darkTheme:buildTheme(dark:true), themeMode:_darkMode?ThemeMode.dark:ThemeMode.light, locale: const Locale('fa'),
    supportedLocales: const [Locale('fa'), Locale('en')],
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
    home: AppShell(store: widget.store),
  );
}
