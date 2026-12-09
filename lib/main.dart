import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_theme.dart';
import 'data/app_store.dart';
import 'pages/app_shell.dart';
import 'core/reminders.dart';
import 'core/locale.dart';
import 'pages/startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.initialize();
  runApp(CampusLifeApp(store: store, showStartup: true));
  ReminderService.attach(store);
}

class CampusLifeApp extends StatefulWidget {
  const CampusLifeApp({required this.store, this.showStartup = false, super.key});
  final AppStore store;
  final bool showStartup;
  @override
  State<CampusLifeApp> createState() => _CampusLifeAppState();
}

class _CampusLifeAppState extends State<CampusLifeApp> {
  late bool _darkMode, _followSystem;
  late String _language;
  late int _weekStart;

  void _readPreferences() {
    _darkMode = widget.store.darkMode;
    _followSystem = widget.store.followSystemTheme;
    _language = widget.store.language;
    _weekStart = widget.store.weekStart;
    AppLocale.english = _language == 'en';
    AppLocale.weekStart = _weekStart;
  }

  @override
  void initState() {
    super.initState();
    _readPreferences();
    widget.store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    if (mounted && (_darkMode != widget.store.darkMode || _followSystem != widget.store.followSystemTheme || _language != widget.store.language || _weekStart != widget.store.weekStart)) {
      setState(_readPreferences);
    }
  }

  @override
  void didUpdateWidget(covariant CampusLifeApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.removeListener(_onStoreChanged);
      _readPreferences();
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
    theme: buildTheme(), darkTheme:buildTheme(dark:true), themeMode: _followSystem ? ThemeMode.system : (_darkMode ? ThemeMode.dark : ThemeMode.light), locale: Locale(_language),
    supportedLocales: const [Locale('fa'), Locale('en')],
    localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    home: widget.showStartup ? StartupPage(store: widget.store) : AppShell(store: widget.store),
  );
}
