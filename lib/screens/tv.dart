import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';

/// Layar panggung / proyektor. Jalankan dengan --dart-define=START_SCREEN=tv
class TvScreen extends StatelessWidget {
  const TvScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.bg0,
        body: Bg(
          child: SafeArea(
            child: Loader<(Papan, Map)>(
              load: () async => (await Api.papan(), await Api.event()),
              every: const Duration(seconds: 5),
              builder: (c, r) {
                final (b, e) = r;
                final top = b.urut.take(5).toList();
                final max = top.isEmpty ? 1 : top.first.suara.clamp(1, 1 << 31);
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(40),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('LEADERBOARD LIVE', style: sans(12, w: w7, c: C.gold, ls: 1.5)),
                          const SizedBox(height: 6),
                          Text('${e['nama']}', style: serif(40)),
                        ]),
                      ),
                      Countdown(
                        end: DateTime.parse('${e['tutup']}'),
                        builder: (d) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('Voting ditutup dalam', style: sans(13, c: C.sub)),
                          Text('${two(d.inDays)} : ${two(d.inHours % 24)} : ${two(d.inMinutes % 60)} : ${two(d.inSeconds % 60)}',
                              style: serif(36, c: C.gold)),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 28),
                    for (final (i, p) in top.indexed)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Frame(
                          color: i == 0 && !b.freeze ? C.gold : Colors.transparent,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            decoration: BoxDecoration(
                              color: i == 0 && !b.freeze ? C.gold.withAlpha(24) : C.card.withAlpha(190),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(children: [
                              SizedBox(
                                  width: 64,
                                  child: Text('${b.freeze ? p.no : i + 1}',
                                      style: serif(36, c: i == 0 && !b.freeze ? C.gold : C.sub))),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(p.nama, style: sans(24, w: w6)),
                                  if (!b.freeze) ...[
                                    const SizedBox(height: 10),
                                    Bar(p.suara / max, color: i == 0 ? C.gold : const Color(0xFF9DA8E6), h: 8),
                                  ],
                                ]),
                              ),
                              const SizedBox(width: 28),
                              if (b.freeze)
                                Text('Tersembunyi', style: sans(16, c: C.muted))
                              else
                                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                                  Text(ribu(p.suara), style: sans(32, w: w7)),
                                  Text('${b.total == 0 ? 0 : (p.suara * 100 / b.total).round()}%',
                                      style: sans(13, c: C.muted)),
                                ]),
                            ]),
                          ),
                        ),
                      ),
                    if (b.ticker != null && !b.freeze) ...[
                      const SizedBox(height: 24),
                      Row(children: [
                        Container(width: 10, height: 10, decoration: const BoxDecoration(color: C.gold, shape: BoxShape.circle)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(b.ticker!, style: sans(18, c: C.sub))),
                      ]),
                    ],
                  ]),
                );
              },
            ),
          ),
        ),
      );
}
