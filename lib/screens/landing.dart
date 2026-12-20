import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api.dart';
import '../ui.dart';
import 'catalog.dart';
import 'cek.dart';
import 'leaderboard.dart';
import 'login.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      Shell(child: Loader<Map>(load: Api.event, builder: (c, e) => _Body(e)));
}

class _Rings extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    for (final r in [[120.0, 70], [90.0, 55], [60.0, 40]]) {
      canvas.drawCircle(
          Offset(s.width - 30, 10),
          r[0].toDouble(),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = C.cyan.withAlpha(r[1].toInt()));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class _Body extends StatelessWidget {
  final Map e;
  const _Body(this.e);

  @override
  Widget build(BuildContext context) {
    final kategori = List<String>.from(e['kategori'] ?? []);
    final end = DateTime.parse('${e['tutup']}');
    final buka = e['status'] == 'dibuka';
    return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
      Row(children: [
        GestureDetector(
          onLongPress: () => nav(context, const LoginScreen()), // pintu masuk panitia
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('E-Vote', style: serif(22, w: w7)),
              const SizedBox(width: 8),
              Text('LOMBA', style: sans(11, w: w6, c: C.gold, ls: 1.5)),
            ],
          ),
        ),
        const Spacer(),
        InkWell(
          onTap: () => nav(context, const LeaderboardScreen()),
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
                color: C.card.withAlpha(200),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: C.line)),
            child: Row(children: [
              const Icon(Icons.bar_chart, size: 18, color: C.cyan),
              const SizedBox(width: 8),
              Text('Peringkat', style: sans(14, w: w6)),
            ]),
          ),
        ),
      ]),
      const SizedBox(height: 22),
      Frame(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: CustomPaint(
              painter: _Rings(),
              child: Container(
                decoration: const BoxDecoration(gradient: grad),
                constraints: const BoxConstraints(minHeight: 206),
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KOMPETISI PUBLIK', style: sans(11, w: w7, c: C.gold, ls: 1.2)),
                    const SizedBox(height: 12),
                    Text('${e['nama']}', style: serif(27)),
                    const SizedBox(height: 12),
                    Text('${e['tagline'] ?? ''}', style: sans(15, c: C.sub)),
                    const SizedBox(height: 12),
                    Container(width: 44, height: 2, color: C.gold),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 20),
      Text('Voting ditutup dalam', style: sans(13, w: w6, c: C.sub)),
      const SizedBox(height: 10),
      Countdown(
        end: end,
        builder: (d) => Row(children: [
          for (final (n, l) in [
            (d.inDays, 'Hari'),
            (d.inHours % 24, 'Jam'),
            (d.inMinutes % 60, 'Menit'),
            (d.inSeconds % 60, 'Detik'),
          ])
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: l == 'Detik' ? 0 : 10),
                child: Box(
                  r: 14,
                  pad: const EdgeInsets.symmetric(vertical: 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(children: [
                      Text(two(n), style: serif(28, c: C.cyan)),
                      Text(l, style: sans(12, w: w5, c: C.sub)),
                    ]),
                  ),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 18),
      GBtn(buka ? 'Mulai Vote' : 'Voting belum dibuka / sudah ditutup',
          buka ? () => nav(context, const CatalogScreen()) : null),
      Center(child: LinkBtn('Cek status transaksi', () => nav(context, const CekScreen()), color: C.cyan)),
      h2('Cara vote'),
      for (final (i, t) in [
        'Pilih peserta favoritmu',
        'Tentukan jumlah suara',
        'Bayar lewat QRIS, suara masuk otomatis',
      ].indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.cyan)),
              child: Text('${i + 1}', style: sans(13, w: w6, c: C.cyan)),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(t, style: sans(15, w: w5))),
          ]),
        ),
      h2('Kategori'),
      Wrap(spacing: 8, runSpacing: 8, children: [for (final k in kategori) Chip2(k, false)]),
      if ('${e['wa'] ?? ''}'.isNotEmpty)
        Center(
          child: LinkBtn('Hubungi panitia', () => launchUrl(Uri.parse('https://wa.me/${e['wa']}'), mode: LaunchMode.externalApplication)),
        ),
    ]);
  }
}
