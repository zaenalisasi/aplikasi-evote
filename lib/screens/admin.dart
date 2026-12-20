import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'panitia.dart';

/// Super Admin: kelola semua event di platform.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminState();
}

class _AdminState extends State<AdminScreen> {
  int _v = 0;

  Future<void> _aksi(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
    if (mounted) setState(() => _v++);
  }

  (String, Color) _st(String s) => switch (s) {
        'dibuka' => ('Voting dibuka', C.green),
        'selesai' => ('Selesai', C.muted),
        _ => ('Ditutup', C.amber),
      };

  @override
  Widget build(BuildContext context) => Shell(
        child: Loader<Map>(
          key: ValueKey(_v),
          load: Api.admin,
          builder: (c, d) {
            final events = (d['events'] as List).cast<Map>();
            final t = d['terakhir'] as Map?;
            return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 16), children: [
              const PHead('Admin', 'Kelola semua event di platform', badge: 'PLATFORM'),
              const SizedBox(height: 16),
              Frame(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(8)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Saldo siap dicairkan (semua event)', style: sans(12, c: C.sub)),
                    const SizedBox(height: 4),
                    Text(rp(nn(d['saldo'])), style: serif(32)),
                    const Divider(color: Color(0x55FFFFFF), height: 18),
                    Text('${d['jumlahEvent']} event · ${d['berjalan']} sedang berjalan', style: sans(12, c: C.sub)),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Box(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Komisi platform per event', style: sans(12, c: C.sub)),
                      Text('${d['komisiPersen']}%', style: serif(26, c: C.cyan)),
                    ]),
                  ),
                  SizedBox(
                    width: 130,
                    child: GBtn('Ubah komisi', () async {
                      final v = await formDialog(context, 'Komisi platform (%)', [('Persen', '${d['komisiPersen']}')]);
                      final n = v == null ? null : num.tryParse(v[0].replaceAll(',', '.'));
                      if (n != null && n >= 0 && n <= 100) await _aksi(() => Api.komisiSimpan(n));
                    }, outline: true, h: 42),
                  ),
                ]),
              ),
              h2('Semua event'),
              for (final e in events)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Box(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${e['nama']}', style: sans(14, w: w6)),
                          const SizedBox(height: 4),
                          Pill(_st('${e['status']}').$1, _st('${e['status']}').$2),
                          const SizedBox(height: 4),
                          Text('Siap cair ${rp(nn(e['siap']))}', style: sans(11, c: C.sub)),
                        ]),
                      ),
                      SizedBox(
                        width: 100,
                        child: GBtn(
                          nn(e['siap']) > 0 && e['dicairkan'] != true ? 'Cairkan' : 'Dicairkan',
                          nn(e['siap']) > 0 && e['dicairkan'] != true
                              ? () async {
                                  if (await konfirmasi(context,
                                      'Catat pencairan ${rp(nn(e['siap']))} untuk ${e['nama']}? Transfer dana dilakukan lewat dashboard payment gateway.')) {
                                    await _aksi(() => Api.cairkan('${e['id']}'));
                                  }
                                }
                              : null,
                          h: 40,
                        ),
                      ),
                    ]),
                  ),
                ),
              if (t != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: Text(
                      'Pencairan terakhir: ${tgl(wib(t['tanggal']))} · ${rp(nn(t['jumlah']))}\nke rekening panitia ${t['event']}.',
                      style: sans(12, c: C.sub).copyWith(height: 1.5)),
                ),
              GBtn('Buat event baru', () async {
                final v = await formDialog(context, 'Buat event baru', [('Nama event', '')]);
                if (v != null && v[0].isNotEmpty) await _aksi(() => Api.eventBuat(v[0]));
              }),
            ]);
          },
        ),
      );
}
