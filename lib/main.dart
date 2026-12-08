import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'centers.dart';
import 'centers_screen.dart';
import 'documents_screen.dart';
import 'query_engine.dart';
import 'query_screen.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final docs = await rootBundle.loadString('assets/data/aadhaar_docs.json');
  final centers = await rootBundle.loadString('assets/data/centers.json');
  runApp(MitraApp(QueryEngine.fromJson(docs), CenterBook.fromJson(centers)));
}

/// Same soft, springy scrolling on every phone.
class _SoftScroll extends MaterialScrollBehavior {
  const _SoftScroll();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics();
}

class MitraApp extends StatelessWidget {
  final QueryEngine engine;
  final CenterBook book;
  const MitraApp(this.engine, this.book, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Aadhaar Mitra',
        scrollBehavior: const _SoftScroll(),
        theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: kPaper,
            colorSchemeSeed: kLeatherTop),
        home: Shell(engine, book),
      );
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
  ];
  static const _navEn = ['Documents', 'Centers', 'Ask'];
  static const _navTa = ['ஆவணங்கள்', 'மையங்கள்', 'கேள்வி'];
  static const _icons = [Icons.fact_check, Icons.location_on, Icons.question_answer];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _go(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    _pc.animateToPage(i, duration: ms(context, 360), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;
    final pages = <Widget>[
      DocumentsScreen(widget.engine, _ta),
      CentersScreen(widget.book, _ta),
      QueryScreen(widget.engine, _ta),
    ];
    return PopScope(
      // Back button: first return to the Documents tab, then leave the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        body: Column(children: [
          LeatherHeader(
            _titles[_tab][_ta ? 1 : 0],
            trailing: Keycap(_ta ? 'English' : 'தமிழ்',
                compact: true, onTap: () => setState(() => _ta = !_ta)),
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
        ]),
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
