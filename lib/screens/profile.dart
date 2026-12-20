import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api.dart';
import '../ui.dart';
import 'checkout.dart';

class ProfileScreen extends StatelessWidget {
  final Peserta p;
  const ProfileScreen(this.p, {super.key});

  @override
  Widget build(BuildContext context) => Shell(
        bottom: GBtn('Vote Sekarang', () => nav(context, CheckoutScreen(p))),
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 10, 20, 16), children: [
          Row(children: [
            CircleBtn(Icons.arrow_back, () => Navigator.pop(context)),
            const Spacer(),
            CircleBtn(Icons.share_outlined, () {
              Clipboard.setData(ClipboardData(text: Uri.base.toString()));
              snack(context, 'Tautan disalin');
            }),
          ]),
          const SizedBox(height: 20),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Frame(child: Padding(padding: const EdgeInsets.all(4), child: Avatar(p.inisial, 80, big: true))),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('NO. ${p.no} · ${p.kategori}'.toUpperCase(), style: sans(11, w: w7, c: C.gold, ls: 1)),
                const SizedBox(height: 4),
                Text(p.nama, style: serif(26)),
                const SizedBox(height: 4),
                Text(p.sekolah, style: sans(13, c: C.sub)),
              ]),
            ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: Box(
                pad: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Peringkat sementara', style: sans(12, c: C.sub)),
                  const SizedBox(height: 6),
                  p.hidden
                      ? Row(children: [const Icon(Icons.lock_outline, size: 18, color: C.muted), const SizedBox(width: 6), Text('Tersembunyi', style: sans(13, c: C.muted))])
                      : Row(children: [Text('#${p.rank}', style: serif(32, c: C.cyan)), const SizedBox(width: 6), trend(p.tren, s: 20)]),
                ]),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Box(
                pad: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Jumlah suara', style: sans(12, c: C.sub)),
                    const SizedBox(height: 6),
                    p.hidden
                        ? Text('Tersembunyi', style: sans(13, c: C.muted))
                        : Text(ribu(p.suara), style: serif(32, c: C.cyan)),
                  ]),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => snack(context, 'Tautan video penampilan belum tersedia'),
            child: Box(
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: C.card2, shape: BoxShape.circle, border: Border.all(color: C.line)),
                  child: const Icon(Icons.play_arrow, size: 20, color: C.cyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Tonton penampilan', style: sans(14, w: w6)),
                    Text('Video dari tautan peserta', style: sans(12, c: C.sub)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: C.muted),
              ]),
            ),
          ),
          h2('Dukungan terbaru'),
          Loader<List<Map>>(
            load: Api.dukungan,
            builder: (c, items) {
              final mine = items.where((m) => '${m['pid']}' == p.id).take(5).toList();
              if (mine.isEmpty) {
                return Text('Belum ada dukungan untuk ditampilkan.', style: sans(14, c: C.muted));
              }
              return Column(children: [
                for (final m in mine)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: Box(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${m['nama']} · ${m['vote']} vote', style: sans(14, w: w6)),
                          if ('${m['pesan'] ?? ''}'.isNotEmpty) Text('${m['pesan']}', style: sans(14, c: C.sub)),
                        ]),
                      ),
                    ),
                  ),
              ]);
            },
          ),
        ]),
      );
}
