import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'centers.dart';
import 'centers_screen.dart';
import 'documents_screen.dart';
import 'query_engine.dart';
import 'mis_screen.dart';
import 'query_screen.dart';
import 'reject_screen.dart';
import 'splash.dart';
import 'ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MitraApp());
}

/// Same soft, springy scrolling on every phone.
class _SoftScroll extends MaterialScrollBehavior {
  const _SoftScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics();
}

class MitraApp extends StatelessWidget {
  const MitraApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Aadhaar Mitra',
    scrollBehavior: const _SoftScroll(),
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: kPaper,
      colorSchemeSeed: kLeatherTop,
    ),
    home: const Boot(),
  );
}

/// Shows the animated splash while the data files load, then fades into the app.
class Boot extends StatefulWidget {
  const Boot({super.key});

  @override
  State<Boot> createState() => _BootState();
}

class _BootState extends State<Boot> {
  Widget? _shell;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final started = DateTime.now();
    try {
      final docs = await rootBundle.loadString('assets/data/aadhaar_docs.json');
      final centers = await rootBundle.loadString('assets/data/centers.json');
      final engine = QueryEngine.fromJson(docs);
      final book = CenterBook.fromJson(centers);
      final reduce = WidgetsBinding
          .instance
          .platformDispatcher
          .accessibilityFeatures
          .disableAnimations;
      final left =
          (reduce ? 400 : 2400) -
          DateTime.now().difference(started).inMilliseconds;
      if (left > 0) await Future<void>.delayed(Duration(milliseconds: left));
      if (!mounted) return;
      setState(
        () => _shell = Shell(engine, book, key: const ValueKey('shell')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Could not load the app data.\n$_error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return AnimatedSwitcher(
      duration: ms(context, 600),
      child: _shell ?? const SplashScreen(key: ValueKey('splash')),
    );
  }
}

class Shell extends StatefulWidget {
  final QueryEngine engine;
  final CenterBook book;
  const Shell(this.engine, this.book, {super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _pc = PageController();
  int _tab = 0;
  bool _ta = false;

  static const _titles = [
    ['Documents', 'ஆவணங்கள்'],
    ['Find center', 'மையம் தேடு'],
    ['Ask a query', 'கேள்விகள்'],
    ['MIS', 'MIS'],
    ['Rejected update', 'நிராகரிக்கப்பட்ட மாற்றம்'],
  ];
  static const _navEn = ['Documents', 'Centers', 'Ask', 'MIS', 'Rejected'];
  static const _navTa = [
    'ஆவணங்கள்',
    'மையங்கள்',
    'கேள்வி',
    'MIS',
    'நிராகரிப்பு',
  ];
  static const _icons = [
    Icons.fact_check,
    Icons.location_on,
    Icons.question_answer,
    Icons.bar_chart,
    Icons.report_problem,
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    _pc.animateToPage(
      i,
      duration: ms(context, 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final pages = <Widget>[
      DocumentsScreen(widget.engine, _ta),
      CentersScreen(widget.book, _ta),
      QueryScreen(widget.engine, widget.book, _ta),
      MisScreen(_ta),
      RejectScreen(_ta),
    ];
    return PopScope(
      // Back button: first return to the Documents tab, then leave the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: Column(
          children: [
            LeatherHeader(
              _titles[_tab][_ta ? 1 : 0],
              trailing: Keycap(
                _ta ? 'English' : 'தமிழ்',
                compact: true,
                onTap: () => setState(() => _ta = !_ta),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _tab = i);
                },
                children: [
                  for (var i = 0; i < pages.length; i++)
                    KeepAlivePage(child: PageFx(_pc, i, pages[i])),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: AnimatedSize(
          duration: ms(context, 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: keyboardOpen
              ? const SizedBox(width: double.infinity, height: 0)
              : NavBar(
                  controller: _pc,
                  index: _tab,
                  labels: _ta ? _navTa : _navEn,
                  icons: _icons,
                  onTap: _go,
                ),
        ),
      ),
    );
  }
}
