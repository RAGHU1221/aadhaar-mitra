import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mis_io.dart';
import 'mis_store.dart';
import 'ui.dart';

/// MIS tab: record each enrollment with how it was paid, see the day's cash / UPI totals,
/// close the day and download the report, and export the last 7 days.
class MisScreen extends StatefulWidget {
  final bool ta;
  const MisScreen(this.ta, {super.key});

  @override
  State<MisScreen> createState() => _MisScreenState();
}

class _MisScreenState extends State<MisScreen> {
  MisBook? _book;
  String _service = 'new';
  String _method = 'cash';
  String? _day; // the day being looked at; null = today
  final _amount = TextEditingController();

  bool get _ta => widget.ta;
  String _t(String en, String ta) => _ta ? ta : en;

  @override
  void initState() {
    super.initState();
    loadMis().then((b) {
      if (!mounted) return;
      setState(() => _book = b);
      _prefill();
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _prefill() {
    _amount.text = '${serviceById(_service).fee}';
  }

  void _msg(String s) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(duration: const Duration(seconds: 2), content: Text(s)),
    );

  Future<void> _save() async {
    try {
      await saveMis(_book!);
    } catch (_) {
      if (mounted)
        _msg(
          _t('Could not save on this phone', 'இந்த போனில் சேமிக்க முடியவில்லை'),
        );
    }
  }

  void _add() {
    final book = _book!;
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null) {
      _msg(_t('Enter the amount', 'தொகையை உள்ளிடுங்கள்'));
      return;
    }
    final e = book.add(_service, amount, _method, DateTime.now());
    if (e == null) {
      _msg(
        _t(
          "Today's report is closed. Reopen it to add.",
          'இன்றைய அறிக்கை முடிக்கப்பட்டுள்ளது. சேர்க்க மீண்டும் திறக்கவும்.',
        ),
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _day = null);
    _save();
    _msg(
      _t(
        'Added: ${serviceById(_service).en}, ${_method == 'upi' ? 'UPI' : 'Cash'} ₹${inr(amount)}',
        'சேர்க்கப்பட்டது: ₹${inr(amount)}',
      ),
    );
  }

  Future<void> _run(Future<void> Function() job) async {
    try {
      await job();
    } catch (_) {
      if (mounted)
        _msg(
          _t('Could not create the report', 'அறிக்கையை உருவாக்க முடியவில்லை'),
        );
    }
  }

  Widget _pill(String label, bool on, VoidCallback tap) => Keycap(
    label,
    compact: true,
    top: on ? kLeatherTop : const Color(0xFFF9F3E5),
    bottom: on ? kLeatherBottom : const Color(0xFFD9CCB0),
    fg: on ? const Color(0xFFF6E7C8) : kInk,
    onTap: tap,
  );

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    Color color = kInk,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: bold ? 17 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  String _dayName(String key, String today, String yesterday) {
    if (key == today) return _t('Today', 'இன்று');
    if (key == yesterday) return _t('Yesterday', 'நேற்று');
    final p = key.split('-');
    return '${p[2]}/${p[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;
    if (book == null) return const Center(child: CircularProgressIndicator());

    final now = DateTime.now();
    final days = MisBook.lastDays(now);
    final today = days.first;
    final yesterday = days[1];
    final key = _day != null && days.contains(_day) ? _day! : today;
    final s = book.summary(key);
    final entries = book.entriesOn(key).reversed.toList();
    final closed = s.closed;
    final week = book.combined(days);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // ---- add an entry
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('What are you doing?', 'என்ன சேவை?'),
                style: const TextStyle(
                  color: kInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: [
                  for (final v in misServices)
                    _pill(_ta ? v.ta : v.en, _service == v.id, () {
                      setState(() => _service = v.id);
                      _prefill();
                    }),
                ],
              ),
              const SizedBox(height: 14),
              InsetBox(
                child: TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: const TextStyle(color: kInk),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixText: '₹ ',
                    hintText: _t('Amount received', 'பெற்ற தொகை'),
                    hintStyle: const TextStyle(color: kSoft),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Keycap(
                      _t('Cash', 'ரொக்கம்'),
                      icon: Icons.payments,
                      top: _method == 'cash'
                          ? const Color(0xFF3F8A52)
                          : const Color(0xFFF9F3E5),
                      bottom: _method == 'cash'
                          ? const Color(0xFF2A5F37)
                          : const Color(0xFFD9CCB0),
                      fg: _method == 'cash' ? Colors.white : kInk,
                      onTap: () => setState(() => _method = 'cash'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Keycap(
                      'UPI',
                      icon: Icons.qr_code_2,
                      top: _method == 'upi'
                          ? const Color(0xFF4F86D8)
                          : const Color(0xFFF9F3E5),
                      bottom: _method == 'upi'
                          ? const Color(0xFF2A5AA8)
                          : const Color(0xFFD9CCB0),
                      fg: _method == 'upi' ? Colors.white : kInk,
                      onTap: () => setState(() => _method = 'upi'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Keycap(
                _t('Add entry', 'பதிவைச் சேர்'),
                icon: Icons.add,
                top: kLeatherTop,
                bottom: kLeatherBottom,
                fg: const Color(0xFFF6E7C8),
                onTap: _add,
              ),
              if (book.isClosed(today))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _t(
                      "Today's report is closed. Reopen it to add more.",
                      'இன்றைய அறிக்கை முடிக்கப்பட்டுள்ளது. மேலும் சேர்க்க மீண்டும் திறக்கவும்.',
                    ),
                    style: const TextStyle(color: kRed, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),

        // ---- pick a day
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            for (final d in days)
              _pill(
                _dayName(d, today, yesterday),
                d == key,
                () => setState(() => _day = d),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // ---- the day's totals
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_t('Report', 'அறிக்கை')} ${dayLabel(key)}',
                      style: const TextStyle(
                        color: kInk,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    closed
                        ? _t('Closed', 'முடிந்தது')
                        : _t('Open', 'திறந்துள்ளது'),
                    style: TextStyle(
                      color: closed ? kGreen : kAmber,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _row(_t('Entries', 'பதிவுகள்'), '${s.count}'),
              _row(
                '${_t('Cash', 'ரொக்கம்')} (${s.cashCount})',
                '₹${inr(s.cash)}',
                color: kGreen,
              ),
              _row(
                'UPI (${s.upiCount})',
                '₹${inr(s.upi)}',
                color: const Color(0xFF2A5AA8),
              ),
              const Divider(color: kEdge),
              _row(_t('Total', 'மொத்தம்'), '₹${inr(s.total)}', bold: true),
              if (s.byService.isNotEmpty) ...[
                const SizedBox(height: 6),
                for (final v in misServices.where(
                  (v) => s.byService.containsKey(v.id),
                ))
                  Text(
                    '${_ta ? v.ta : v.en}: ${s.byService[v.id]!.count} · ₹${inr(s.byService[v.id]!.amount)}',
                    style: const TextStyle(color: kSoft, fontSize: 12),
                  ),
              ],
              const SizedBox(height: 12),
              Keycap(
                closed
                    ? _t('Reopen this day', 'மீண்டும் திற')
                    : _t('Complete this day', 'நாளை முடி'),
                icon: closed ? Icons.lock_open : Icons.task_alt,
                top: closed ? const Color(0xFFF9F3E5) : const Color(0xFF3F8A52),
                bottom: closed
                    ? const Color(0xFFD9CCB0)
                    : const Color(0xFF2A5F37),
                fg: closed ? kInk : Colors.white,
                onTap: () {
                  setState(() {
                    if (closed) {
                      book.reopen(key);
                    } else {
                      book.close(key);
                    }
                  });
                  _save();
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Keycap(
                      _t('Download PDF', 'PDF பதிவிறக்கு'),
                      icon: Icons.picture_as_pdf,
                      onTap: () => _run(() => shareMisPdf(book, [key])),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Keycap(
                      _t('Download CSV', 'CSV பதிவிறக்கு'),
                      icon: Icons.table_chart,
                      onTap: () => _run(() => shareMisCsv(book, [key])),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ---- last 7 days
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _t('Last 7 days', 'கடந்த 7 நாட்கள்'),
                style: const TextStyle(
                  color: kInk,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              _row(_t('Entries', 'பதிவுகள்'), '${week.count}'),
              _row(
                '${_t('Cash', 'ரொக்கம்')} (${week.cashCount})',
                '₹${inr(week.cash)}',
                color: kGreen,
              ),
              _row(
                'UPI (${week.upiCount})',
                '₹${inr(week.upi)}',
                color: const Color(0xFF2A5AA8),
              ),
              const Divider(color: kEdge),
              _row(_t('Total', 'மொத்தம்'), '₹${inr(week.total)}', bold: true),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Keycap(
                      _t('Week PDF', 'வார PDF'),
                      icon: Icons.picture_as_pdf,
                      onTap: () => _run(() => shareMisPdf(book, days)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Keycap(
                      _t('Week CSV', 'வார CSV'),
                      icon: Icons.table_chart,
                      onTap: () => _run(() => shareMisCsv(book, days)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _t(
                  'Reports are kept on this phone for 7 days. Older days are deleted automatically.',
                  'அறிக்கைகள் இந்த போனில் 7 நாட்கள் இருக்கும். பழையவை தானாக நீக்கப்படும்.',
                ),
                style: const TextStyle(color: kSoft, fontSize: 11),
              ),
            ],
          ),
        ),

        // ---- the day's entries
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              _t('No entries for this day.', 'இந்த நாளுக்குப் பதிவுகள் இல்லை.'),
              style: const TextStyle(color: kSoft),
            ),
          ),
        for (final e in entries)
          PaperCard(
            key: ValueKey(e.id),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _ta
                            ? serviceById(e.service).ta
                            : serviceById(e.service).en,
                        style: const TextStyle(
                          color: kInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${e.time} · ${e.method == 'upi' ? 'UPI' : _t('Cash', 'ரொக்கம்')}',
                        style: const TextStyle(color: kSoft, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  '₹${inr(e.amount)}',
                  style: const TextStyle(
                    color: kInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!closed)
                  IconButton(
                    tooltip: _t('Delete', 'நீக்கு'),
                    icon: const Icon(Icons.delete_outline, color: kRed),
                    onPressed: () {
                      setState(() => book.remove(e.id));
                      _save();
                    },
                  ),
              ],
            ),
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}
