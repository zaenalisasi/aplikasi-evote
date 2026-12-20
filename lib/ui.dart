import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const bg0 = Color(0xFF03050F), bg = Color(0xFF070B22), top = Color(0xFF0D234B),
      glow = Color(0xFF2E216F), card = Color(0xFF111A3D), card2 = Color(0xFF182043),
      line = Color(0xFF263463), txt = Color(0xFFF2F5FF), sub = Color(0xFFB4C0E4),
      muted = Color(0xFF8A97BE), blue = Color(0xFF3B6BF5), violet = Color(0xFF5648E6),
      cyan = Color(0xFF7ED6F2), gold = Color(0xFFE6BD55), green = Color(0xFF3DDC97),
      red = Color(0xFFFF6B6B), amber = Color(0xFFF5B84A);
}

const grad = LinearGradient(colors: [C.blue, C.violet]);
const w5 = FontWeight.w500, w6 = FontWeight.w600, w7 = FontWeight.w700;

TextStyle serif(double s, {FontWeight w = w6, Color c = C.txt}) =>
    GoogleFonts.playfairDisplay(fontSize: s, fontWeight: w, color: c);
TextStyle sans(double s, {FontWeight w = FontWeight.w400, Color c = C.txt, double? ls}) =>
    GoogleFonts.inter(fontSize: s, fontWeight: w, color: c, letterSpacing: ls);

String ribu(num n) =>
    n.round().abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
String rp(num n) => '${n < 0 ? '-' : ''}Rp${ribu(n)}';
String two(int n) => n.toString().padLeft(2, '0');
num nn(Object? v) => num.tryParse('$v') ?? 0;

const _bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

/// ISO (UTC) dari server -> waktu WIB.
DateTime wib(Object? iso) => DateTime.parse('$iso').toUtc().add(const Duration(hours: 7));
String tgl(DateTime d) => '${d.day} ${_bln[d.month - 1]} ${d.year}';
String jam(DateTime d) => '${two(d.hour)}.${two(d.minute)} WIB';

/// Waktu WIB (komponen jam dinding) -> ISO UTC untuk dikirim ke server.
String isoWib(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day, d.hour, d.minute).subtract(const Duration(hours: 7)).toIso8601String();

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));
Future<T?> nav<T>(BuildContext c, Widget w) =>
    Navigator.push<T>(c, MaterialPageRoute(builder: (_) => w));

class _Brackets extends CustomPainter {
  final Color col;
  final double len, inset;
  _Brackets(this.col, this.len, this.inset);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final w = s.width - inset, h = s.height - inset, i = inset;
    for (final q in [[i, i, 1.0, 1.0], [w, i, -1.0, 1.0], [i, h, 1.0, -1.0], [w, h, -1.0, -1.0]]) {
      canvas.drawPath(
          Path()
            ..moveTo(q[0] + q[2] * len, q[1])
            ..lineTo(q[0], q[1])
            ..lineTo(q[0], q[1] + q[3] * len),
          p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Siku di empat sudut (ciri desain).
class Frame extends StatelessWidget {
  final Widget child;
  final Color color;
  const Frame({super.key, required this.child, this.color = C.gold});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _Brackets(color, 12, 0), child: child);
}

class Bg extends StatelessWidget {
  final Widget child;
  const Bg({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [C.top, C.bg], stops: [0, .45]),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(-1, 1.05), radius: .9, colors: [C.glow.withAlpha(170), Colors.transparent]),
            ),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _Brackets(C.cyan.withAlpha(90), 16, 8))),
        Positioned.fill(child: child),
      ]);
}

/// Kerangka layar mobile (lebar maks 430 di tengah) dengan latar gradien.
class Shell extends StatelessWidget {
  final Widget child;
  final Widget? bottom;
  const Shell({super.key, required this.child, this.bottom});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.bg0,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Bg(
                child: Column(children: [
                  Expanded(child: child),
                  if (bottom != null)
                    Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: bottom),
                ]),
              ),
            ),
          ),
        ),
      );
}

class CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const CircleBtn(this.icon, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: C.card.withAlpha(200), shape: BoxShape.circle, border: Border.all(color: C.line)),
          child: Icon(icon, size: 20, color: C.txt),
        ),
      );
}

class TopBar extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const TopBar(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: Row(children: [
          CircleBtn(Icons.arrow_back, () => Navigator.maybePop(context)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: serif(22))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// Tombol utama (gradien) atau outline (cyan).
class GBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool outline;
  final double h;
  const GBtn(this.label, this.onTap, {super.key, this.outline = false, this.h = 56});

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Material(
          color: Colors.transparent,
          child: Ink(
            height: h,
            decoration: BoxDecoration(
              gradient: outline ? null : grad,
              color: outline ? C.card.withAlpha(110) : null,
              borderRadius: BorderRadius.circular(16),
              border: outline ? Border.all(color: C.cyan.withAlpha(150)) : null,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: Center(
                child: Text(label, style: sans(outline ? 14.5 : 16, w: w6, c: outline ? C.cyan : Colors.white)),
              ),
            ),
          ),
        ),
      );
}

class LinkBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  const LinkBtn(this.label, this.onTap, {super.key, this.color = C.sub});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        child: Text(label, style: sans(14, w: w6, c: color)),
      );
}

class Box extends StatelessWidget {
  final Widget child;
  final EdgeInsets pad;
  final Color? color, border;
  final double r, bw;
  const Box(
      {super.key,
      required this.child,
      this.pad = const EdgeInsets.all(14),
      this.color,
      this.border,
      this.r = 16,
      this.bw = 1});

  @override
  Widget build(BuildContext context) => Container(
        padding: pad,
        decoration: BoxDecoration(
          color: color ?? C.card.withAlpha(215),
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: border ?? C.line, width: bw),
        ),
        child: child,
      );
}

class Pill extends StatelessWidget {
  final String t;
  final Color fg;
  const Pill(this.t, this.fg, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: fg.withAlpha(40),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withAlpha(90)),
        ),
        child: Text(t, style: sans(11, w: w6, c: fg)),
      );
}

Color statusColor(String s) => switch (s) { 'success' => C.green, 'pending' => C.amber, _ => C.red };
Widget statusPill(String s) =>
    Pill(s == 'success' ? 'Success' : s == 'pending' ? 'Pending' : 'Expired', statusColor(s));

class Avatar extends StatelessWidget {
  final String t;
  final double s;
  final bool big;
  const Avatar(this.t, this.s, {super.key, this.big = false});

  @override
  Widget build(BuildContext context) => Container(
        width: s,
        height: s,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: big ? grad : null,
          color: big ? null : const Color(0xFF1B2A52),
          borderRadius: BorderRadius.circular(s * .26),
        ),
        child: Text(t, style: serif(s * .34, c: big ? C.gold : C.cyan)),
      );
}

class Chip2 extends StatelessWidget {
  final String t;
  final bool on;
  final VoidCallback? onTap;
  const Chip2(this.t, this.on, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            gradient: on ? grad : null,
            color: on ? null : C.card.withAlpha(200),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: on ? Colors.transparent : C.line),
          ),
          child: Text(t, style: sans(13, w: w6)),
        ),
      );
}

/// Tab segmen (Pending/Success/Expired, Panitia/Admin).
class Seg extends StatelessWidget {
  final List<(String, String)> items;
  final String sel;
  final Color Function(String)? accent;
  final ValueChanged<String>? onTap;
  const Seg(this.items, this.sel, {super.key, this.accent, this.onTap});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: C.card.withAlpha(200),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: C.line),
        ),
        child: Row(children: [
          for (final (k, l) in items)
            Expanded(
              child: GestureDetector(
                onTap: onTap == null ? null : () => onTap!(k),
                child: Container(
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel == k ? C.card2 : null,
                    borderRadius: BorderRadius.circular(18),
                    border: sel == k && accent != null ? Border.all(color: accent!(k).withAlpha(160)) : null,
                  ),
                  child: Text(l,
                      style: sans(13,
                          w: sel == k ? w6 : w5, c: sel == k ? (accent?.call(k) ?? C.txt) : C.sub)),
                ),
              ),
            ),
        ]),
      );
}

class Bar extends StatelessWidget {
  final double v, h;
  final Color color;
  const Bar(this.v, {super.key, this.color = C.blue, this.h = 6});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(h),
        child: LinearProgressIndicator(
            value: v.clamp(0.0, 1.0), minHeight: h, color: color, backgroundColor: const Color(0xFF1B2447)),
      );
}

Widget trend(int t, {double s = 16}) => t > 0
    ? Icon(Icons.arrow_upward, size: s, color: C.green)
    : t < 0
        ? Icon(Icons.arrow_downward, size: s, color: C.red)
        : Icon(Icons.remove, size: s, color: C.muted);

InputDecoration inputDeco(String hint, {Widget? prefix, Widget? suffix}) {
  final ob = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.line));
  return InputDecoration(
    hintText: hint,
    hintStyle: sans(14, c: C.muted),
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: C.card.withAlpha(215),
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: ob,
    enabledBorder: ob,
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: C.cyan, width: 1.4)),
  );
}

Widget tf(TextEditingController c, String hint,
        {ValueChanged<String>? onChanged,
        bool obscure = false,
        TextInputType? type,
        int maxLines = 1,
        int? maxLength,
        Widget? prefix,
        Widget? suffix}) =>
    TextField(
      controller: c,
      onChanged: onChanged,
      obscureText: obscure,
      keyboardType: type,
      maxLines: obscure ? 1 : maxLines,
      maxLength: maxLength,
      cursorColor: C.cyan,
      style: sans(14),
      decoration: inputDeco(hint, prefix: prefix, suffix: suffix),
    );

Widget lbl(String t) =>
    Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Text(t, style: sans(12, w: w6)));
Widget h2(String t) =>
    Padding(padding: const EdgeInsets.only(top: 22, bottom: 10), child: Text(t, style: serif(20)));

/// Dialog isian sederhana. Mengembalikan nilai tiap kolom, atau null jika dibatalkan.
Future<List<String>?> formDialog(BuildContext c, String title, List<(String, String)> fields) {
  final ctl = [for (final f in fields) TextEditingController(text: f.$2)];
  return showDialog<List<String>>(
    context: c,
    builder: (dc) => AlertDialog(
      backgroundColor: C.card2,
      title: Text(title, style: serif(20)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < fields.length; i++) ...[
            lbl(fields[i].$1),
            tf(ctl[i], '', maxLines: fields[i].$1.contains('CSV') ? 6 : 1),
          ],
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dc), child: Text('Batal', style: sans(14, c: C.muted))),
        TextButton(
          onPressed: () => Navigator.pop(dc, [for (final x in ctl) x.text.trim()]),
          child: Text('Simpan', style: sans(14, w: w6, c: C.cyan)),
        ),
      ],
    ),
  );
}

Future<bool> konfirmasi(BuildContext c, String teks) async =>
    await showDialog<bool>(
      context: c,
      builder: (dc) => AlertDialog(
        backgroundColor: C.card2,
        content: Text(teks, style: sans(14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dc, false), child: Text('Batal', style: sans(14, c: C.muted))),
          TextButton(onPressed: () => Navigator.pop(dc, true), child: Text('Ya', style: sans(14, w: w6, c: C.cyan))),
        ],
      ),
    ) ??
    false;

/// Ikon heksagon (status/login).
class Hex extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double s;
  const Hex(this.icon, this.color, {super.key, this.s = 120});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: s,
        height: s,
        child: CustomPaint(
          painter: _HexPainter(color),
          child: Center(
            child: Container(
              width: s * .5,
              height: s * .5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(40),
                border: Border.all(color: color.withAlpha(120)),
              ),
              child: Icon(icon, color: color, size: s * .24),
            ),
          ),
        ),
      );
}

class _HexPainter extends CustomPainter {
  final Color color;
  _HexPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.width / 2 - 2;
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final a = (60 * i - 90) * math.pi / 180;
      final p = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color.withAlpha(110));
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class Countdown extends StatefulWidget {
  final DateTime end;
  final Widget Function(Duration) builder;
  const Countdown({super.key, required this.end, required this.builder});

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _t;
  Duration _left = Duration.zero;

  void _tick() {
    final d = widget.end.difference(DateTime.now());
    _left = d.isNegative ? Duration.zero : d;
  }

  @override
  void initState() {
    super.initState();
    _tick();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(_tick));
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_left);
}

/// Memuat data async, menampilkan "Tidak dapat terhubung ke server" + Coba lagi, auto-refresh opsional.
class Loader<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) builder;
  final Duration? every;
  const Loader({super.key, required this.load, required this.builder, this.every});

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  late Future<T> _f;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _f = widget.load();
    if (widget.every != null) {
      _t = Timer.periodic(widget.every!, (_) {
        widget.load().then((v) {
          if (mounted) setState(() => _f = Future.value(v));
        }).catchError((_) {});
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _f,
        builder: (c, s) {
          if (s.hasData) return widget.builder(c, s.data as T);
          if (s.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off_outlined, size: 44, color: C.muted),
                  const SizedBox(height: 14),
                  Text('Tidak dapat terhubung ke server. Periksa koneksi internet.',
                      textAlign: TextAlign.center, style: sans(14, c: C.sub)),
                  const SizedBox(height: 6),
                  Text('${s.error}',
                      textAlign: TextAlign.center,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: sans(11, c: C.muted)),
                  const SizedBox(height: 18),
                  SizedBox(width: 180, child: GBtn('Coba lagi', () => setState(() => _f = widget.load()), h: 48)),
                ]),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator(color: C.cyan));
        },
      );
}
