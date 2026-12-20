import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'catalog.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  Widget _rank(int i) {
    if (i > 2) return SizedBox(width: 30, child: Text('${i + 1}', style: serif(20, c: C.cyan)));
    final c = [C.gold, const Color(0xFFC9D1E6), const Color(0xFFD9A066)][i];
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(shape: BoxShape.circle, color: c),
      child: Text('${i + 1}', style: sans(13, w: w7, c: const Color(0xFF1A1F3A))),
    );
  }

  @override
  Widget build(BuildContext context) => Shell(
        bottom: GBtn('Vote Sekarang', () => nav(context, const CatalogScreen())),
        child: Loader<(Papan, Map)>(
          load: () async => (await Api.papan(), await Api.event()),
          every: const Duration(seconds: 10),
          builder: (c, r) {
            final (b, e) = r;
            final max = b.urut.isEmpty ? 1 : b.urut.first.suara.clamp(1, 1 << 31);
            return Column(children: [
              TopBar('Peringkat',
                  trailing: b.freeze
                      ? const Pill('FREEZE', C.gold)
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: C.green.withAlpha(40),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: C.green.withAlpha(90))),
                          child: Row(children: [
                            Container(width: 7, height: 7, decoration: const BoxDecoration(color: C.green, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text('LIVE', style: sans(11, w: w7, c: C.green, ls: 1)),
                          ]),
                        )),
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
                  if (b.freeze) ...[
                    Frame(
                      child: Box(
                        color: C.gold.withAlpha(22),
                        border: C.gold.withAlpha(130),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(color: C.gold.withAlpha(40), borderRadius: BorderRadius.circular(8)),
                            child: const Icon(Icons.lock_outline, size: 18, color: C.gold),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Mode Freeze aktif', style: serif(16)),
                              const SizedBox(height: 2),
                              Text('Jumlah suara dan peringkat disembunyikan sampai pengumuman di panggung.',
                                  style: sans(12, c: C.sub).copyWith(height: 1.4)),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Pengumuman juara dalam', style: sans(12, c: C.sub)),
                    const SizedBox(height: 4),
                    Countdown(
                      end: DateTime.parse('${e['tutup']}'),
                      builder: (d) => Row(children: [
                        Text('${two(d.inHours)} : ${two(d.inMinutes % 60)} : ${two(d.inSeconds % 60)}',
                            style: serif(26, c: C.cyan)),
                        const Spacer(),
                        Text(e['status'] == 'dibuka' ? 'Voting masih dibuka' : 'Voting ditutup',
                            style: sans(12, w: w6, c: C.green)),
                      ]),
                    ),
                    const SizedBox(height: 14),
                  ] else ...[
                    Text('Diperbarui otomatis. Jumlah suara bisa disembunyikan panitia pada 2 jam terakhir.',
                        style: sans(13, c: C.sub).copyWith(height: 1.4)),
                    const SizedBox(height: 14),
                  ],
                  for (final (i, p) in b.urut.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Box(
                        pad: const EdgeInsets.all(12),
                        border: !b.freeze && i == 0 ? C.gold : null,
                        bw: !b.freeze && i == 0 ? 1.5 : 1,
                        child: Row(children: [
                          b.freeze ? SizedBox(width: 30, child: Text('${p.no}', style: serif(20, c: C.sub))) : _rank(i),
                          const SizedBox(width: 6),
                          Expanded(
                            child: b.freeze
                                ? Row(children: [
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(p.nama, style: sans(14, w: w6), maxLines: 1, overflow: TextOverflow.ellipsis),
                                        Text(p.sekolah, style: sans(11, c: C.muted)),
                                      ]),
                                    ),
                                    Text('Tersembunyi', style: sans(11, c: C.muted)),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.lock_outline, size: 14, color: C.muted),
                                  ])
                                : Column(children: [
                                    Row(children: [
                                      Expanded(child: Text(p.nama, style: sans(14, w: w6), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                      Text(ribu(p.suara), style: sans(13, w: w7, c: C.cyan)),
                                    ]),
                                    const SizedBox(height: 8),
                                    Bar(p.suara / max, color: i == 0 ? C.gold : C.blue),
                                  ]),
                          ),
                          if (!b.freeze) ...[
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 40,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                Text('${b.total == 0 ? 0 : (p.suara * 100 / b.total).round()}%', style: sans(12, w: w6)),
                                trend(p.tren),
                              ]),
                            ),
                          ],
                        ]),
                      ),
                    ),
                  if (b.freeze)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('Urutan di atas berdasarkan nomor tampil, bukan peringkat. Kamu tetap bisa vote sampai voting ditutup.',
                          style: sans(12, c: C.sub).copyWith(height: 1.4)),
                    )
                  else if (b.ticker != null)
                    Frame(
                      color: C.cyan,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(6)),
                        child: SizedBox(
                          width: double.infinity,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('DUKUNGAN TERBARU', style: sans(10, w: w7, c: C.gold, ls: 1.2)),
                            const SizedBox(height: 6),
                            Text(b.ticker!, style: sans(14, w: w5)),
                          ]),
                        ),
                      ),
                    ),
                ]),
              ),
            ]);
          },
        ),
      );
}
