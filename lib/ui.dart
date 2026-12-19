import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'query_engine.dart';

const kLeatherTop = Color(0xFF7A4B2A);
const kLeatherBottom = Color(0xFF5A3519);
const kPaper = Color(0xFFE9DFCB);
const kCard = Color(0xFFFFFAF0);
const kInk = Color(0xFF3B2A1A);
const kEdge = Color(0xFFCDBB94);
const kSoft = Color(0xFF7A6A4E);
const kGreen = Color(0xFF2F6B3C);
const kAmber = Color(0xFFA86B12);
const kRed = Color(0xFFA32D2D);

/// Animation duration that collapses to zero when the phone's "reduce motion" setting is on.
Duration ms(BuildContext c, int v) => MediaQuery.of(c).disableAnimations
    ? Duration.zero
    : Duration(milliseconds: v);

/// AnimatedSwitcher layout that keeps old/new children full width and top aligned.
Widget topStackLayout(Widget? current, List<Widget> previous) => Stack(
  alignment: Alignment.topCenter,
  fit: StackFit.passthrough,
  children: [...previous, if (current != null) current],
);

class Keycap extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color top, bottom, fg;
  final bool compact;
  const Keycap(
    this.label, {
    super.key,
    required this.onTap,
    this.icon,
    this.top = const Color(0xFFF9F3E5),
    this.bottom = const Color(0xFFD9CCB0),
    this.fg = kInk,
    this.compact = false,
  });

  @override
  State<Keycap> createState() => _KeycapState();
}

class _KeycapState extends State<Keycap> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final edge = Color.lerp(widget.bottom, Colors.black, .35)!;
    return GestureDetector(
      onTapDown: (_) => setState(() => down = true),
      onTapUp: (_) => setState(() => down = false),
      onTapCancel: () => setState(() => down = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, down ? 2 : 0, 0),
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 10 : 14,
          vertical: widget.compact ? 7 : 11,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [widget.top, widget.bottom],
          ),
          boxShadow: [
            BoxShadow(color: edge, offset: Offset(0, down ? 1 : 3)),
            if (!down)
              const BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 5),
                blurRadius: 6,
              ),
          ],
        ),
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: widget.fg, end: widget.fg),
          duration: const Duration(milliseconds: 220),
          builder: (context, fg, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: widget.compact ? 16 : 20, color: fg),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: widget.compact ? 12 : 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaperCard extends StatelessWidget {
  final Widget child;
  const PaperCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: kEdge),
      boxShadow: const [
        BoxShadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 5),
      ],
    ),
    child: child,
  );
}

class Led extends StatelessWidget {
  final String text;
  final bool on;
  const Led(this.text, this.on, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFF0D1A10),
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: on ? const Color(0xFF46FF7A) : const Color(0xFFFF6A5A),
      ),
    ),
  );
}

class Stamp extends StatelessWidget {
  final String text;
  final Color color;
  const Stamp(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 1.8, end: 1.0),
    duration: ms(context, 420),
    curve: Curves.easeOutBack,
    builder: (_, sc, child) => Opacity(
      opacity: ((1.8 - sc) / 0.8).clamp(0.0, 1.0).toDouble(),
      child: Transform.rotate(
        angle: -0.06,
        child: Transform.scale(scale: sc, child: child),
      ),
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Stitch extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xFFD2AD74)
      ..strokeWidth = 2;
    for (double x = 0; x < s.width; x += 9) {
      c.drawLine(Offset(x, 1), Offset(x + 5, 1), p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class LeatherHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const LeatherHeader(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      16,
      MediaQuery.of(context).padding.top + 12,
      12,
      0,
    ),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [kLeatherTop, kLeatherBottom],
      ),
      boxShadow: [
        BoxShadow(color: Colors.black45, offset: Offset(0, 3), blurRadius: 6),
      ],
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: ms(context, 250),
                    transitionBuilder: (w, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(a),
                        child: w,
                      ),
                    ),
                    child: Text(
                      title,
                      key: ValueKey(title),
                      style: const TextStyle(
                        color: Color(0xFFF6E7C8),
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Text(
                    'Aadhaar Mitra · ஆதார் மித்ரா',
                    style: TextStyle(color: Color(0xFFE6D2A8), fontSize: 12),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 4,
          width: double.infinity,
          child: CustomPaint(painter: _Stitch()),
        ),
        const SizedBox(height: 6),
      ],
    ),
  );
}

class Tickbox extends StatelessWidget {
  final bool on;
  const Tickbox(this.on, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: const Color(0xFFA8956F)),
      boxShadow: const [
        BoxShadow(color: Colors.black26, offset: Offset(0, 1), blurRadius: 2),
      ],
    ),
    child: AnimatedScale(
      scale: on ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: const Icon(Icons.check, size: 16, color: kGreen),
    ),
  );
}

class InsetBox extends StatelessWidget {
  final Widget child;
  const InsetBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFC9BC9E), Color(0xFFD8CCB2)],
      ),
      borderRadius: BorderRadius.circular(10),
    ),
    child: child,
  );
}

class ChipWrap extends StatelessWidget {
  final List<QuickAsk> chips;
  final void Function(QuickAsk) onChip;
  const ChipWrap(this.chips, this.onChip, {super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 10,
    children: [
      for (final c in chips)
        Keycap(c.label, compact: true, onTap: () => onChip(c)),
    ],
  );
}

/// Paper card that renders an [Answer]: title, yes/no checks, tickable document groups, notes.
class AnswerCard extends StatelessWidget {
  final Answer a;
  final bool ta;
  final String keyPrefix;
  final Set<String> ticked;
  final void Function(String) onToggle;
  final void Function(QuickAsk) onChip;
  final void Function(String letter)? onForm;
  const AnswerCard({
    super.key,
    required this.a,
    required this.ta,
    required this.keyPrefix,
    required this.ticked,
    required this.onToggle,
    required this.onChip,
    this.onForm,
  });

  @override
  Widget build(BuildContext context) {
    final okColor = a.found ? kGreen : kAmber;
    final plain = Theme.of(context).copyWith(dividerColor: Colors.transparent);
    return PaperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.title,
                  style: const TextStyle(
                    color: kInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Stamp(
                a.found
                    ? (ta ? 'UIDAI பட்டியல்' : 'UIDAI LIST')
                    : (ta ? 'உறுதியில்லை' : 'NOT SURE'),
                okColor,
              ),
            ],
          ),
          if (a.lead != null) ...[
            const SizedBox(height: 6),
            Text(a.lead!, style: const TextStyle(color: kInk)),
          ],
          for (final c in a.checks)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    c.ok ? Icons.check_circle : Icons.cancel,
                    size: 18,
                    color: c.ok ? kGreen : kRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(c.label, style: const TextStyle(color: kInk)),
                  ),
                ],
              ),
            ),
          for (var gi = 0; gi < a.groups.length; gi++)
            Theme(
              data: plain,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: gi == 0 || a.groups[gi].items.length <= 8,
                title: Text(
                  '${a.groups[gi].label} (${a.groups[gi].items.length})',
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                children: [
                  for (final it in a.groups[gi].items)
                    InkWell(
                      onTap: () => onToggle('$keyPrefix|$gi|${it.id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Tickbox(ticked.contains('$keyPrefix|$gi|${it.id}')),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    it.name,
                                    style: const TextStyle(
                                      color: kInk,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (it.note != null)
                                    Text(
                                      it.note!,
                                      style: const TextStyle(
                                        color: kSoft,
                                        fontSize: 12,
                                      ),
                                    ),
                                  if (it.form != null && onForm != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Keycap(
                                        ta
                                            ? 'உறுதிமொழிப் பத்திரம் பதிவிறக்கு (PDF)'
                                            : 'Download affidavit (PDF)',
                                        compact: true,
                                        icon: Icons.download,
                                        top: const Color(0xFF4F86D8),
                                        bottom: const Color(0xFF2A5AA8),
                                        fg: Colors.white,
                                        onTap: () => onForm!(it.form!),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (a.rules.isNotEmpty)
            Theme(
              data: plain,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: a.groups.isEmpty,
                title: Text(
                  ta ? 'முக்கியக் குறிப்புகள்' : 'Important notes',
                  style: const TextStyle(
                    color: kInk,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                children: [
                  for (final r in a.rules)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  ', style: TextStyle(color: kSoft)),
                          Expanded(
                            child: SelectableText(
                              r,
                              style: const TextStyle(color: kInk, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (a.chips.isNotEmpty) ...[
            const SizedBox(height: 6),
            ChipWrap(a.chips, onChip),
          ],
        ],
      ),
    );
  }
}

/// Fades and slides its child up the first time it appears (optionally after a delay).
class AppearIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  const AppearIn({super.key, required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) {
    final total = 380 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: ms(context, total),
      curve: Interval(delayMs / total, 1.0, curve: Curves.easeOutCubic),
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: c),
      ),
      child: child,
    );
  }
}

/// Three pulsing dots shown while an answer is being "written".
class TypingDots extends StatefulWidget {
  const TypingDots({super.key});

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PaperCard(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Opacity(
                opacity:
                    0.3 +
                    0.7 *
                        (0.5 +
                            0.5 * math.sin((_c.value * 2 - i * 0.3) * math.pi)),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: kSoft,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Current (fractional) page of a PageController, safe before first layout.
double pageOf(PageController c, int fallback) {
  try {
    return (c.hasClients ? c.page : null) ?? fallback.toDouble();
  } catch (_) {
    return fallback.toDouble();
  }
}

/// Keeps a PageView page (and its state) alive when it is off screen.
class KeepAlivePage extends StatefulWidget {
  final Widget child;
  const KeepAlivePage({super.key, required this.child});

  @override
  State<KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Fades and shrinks a page slightly while it is being swiped away.
class PageFx extends StatelessWidget {
  final PageController controller;
  final int index;
  final Widget child;
  const PageFx(this.controller, this.index, this.child, {super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: child,
    builder: (_, ch) {
      final d = (pageOf(controller, index) - index)
          .abs()
          .clamp(0.0, 1.0)
          .toDouble();
      return Opacity(
        opacity: 1 - 0.5 * d,
        child: Transform.scale(scale: 1 - 0.05 * d, child: ch),
      );
    },
  );
}

/// Bottom navigation: a carved groove with a leather key that slides under the active tab.
class NavBar extends StatelessWidget {
  final PageController controller;
  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final void Function(int) onTap;
  const NavBar({
    super.key,
    required this.controller,
    required this.index,
    required this.labels,
    required this.icons,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = labels.length;
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFDDD0B4),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, -2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFC3B594), Color(0xFFD8CCB2)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: LayoutBuilder(
          builder: (context, bc) {
            final w = bc.maxWidth / n;
            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final page = pageOf(controller, index);
                return Stack(
                  children: [
                    Positioned(
                      left: page * w + 3,
                      top: 3,
                      width: w - 6,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [kLeatherTop, kLeatherBottom],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF3A2210),
                              offset: Offset(0, 2),
                            ),
                            BoxShadow(
                              color: Colors.black38,
                              offset: Offset(0, 4),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < n; i++)
                          Expanded(child: _item(i, page)),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _item(int i, double page) {
    final t = (1 - (page - i).abs()).clamp(0.0, 1.0).toDouble();
    final fg = Color.lerp(kInk, const Color(0xFFF6E7C8), t)!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap(i);
      },
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icons[i], size: 18, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                labels[i],
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
