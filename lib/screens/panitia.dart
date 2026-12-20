import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../api.dart';
import '../save_file.dart';
import '../ui.dart';
import 'landing.dart';

void keluar(BuildContext c) {
  Sesi.keluar();
  Navigator.pushAndRemoveUntil(c, MaterialPageRoute(builder: (_) => const LandingScreen()), (r) => false);
}

const _items = [
  (Icons.home_outlined, 'Beranda'),
  (Icons.calendar_today_outlined, 'Event'),
  (Icons.people_outline, 'Peserta'),
  (Icons.receipt_long_outlined, 'Transaksi'),
  (Icons.description_outlined, 'Laporan'),
];

Widget _page(int i) => const [
      DashboardScreen(),
      EventScreen(),
      PesertaAdminScreen(),
      TransaksiScreen(),
      LaporanScreen(),
    ][i];

void goTab(BuildContext c, int i) => Navigator.pushReplacement(
    c,
    PageRouteBuilder(
        pageBuilder: (_, __, ___) => _page(i),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero));

class PShell extends StatelessWidget {
  final int i;
  final Widget child;
  const PShell(this.i, this.child, {super.key});

  @override
  Widget build(BuildContext context) => Shell(
        bottom: Box(
          pad: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          r: 22,
          child: Row(children: [
            for (final (n, (ic, l)) in _items.indexed)
              Expanded(
                child: InkWell(
                  onTap: n == i ? null : () => goTab(context, n),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 18, height: 2, color: n == i ? C.gold : Colors.transparent),
                    const SizedBox(height: 6),
                    Icon(ic, size: 20, color: n == i ? C.cyan : C.muted),
                    const SizedBox(height: 2),
                    Text(l, style: sans(10.5, w: n == i ? w6 : w5, c: n == i ? C.cyan : C.muted)),
                  ]),
                ),
              ),
          ]),
        ),
        child: child,
      );
}

class PHead extends StatelessWidget {
  final String title, sub, badge;
  const PHead(this.title, this.sub, {super.key, this.badge = 'PANITIA'});

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: serif(28)),
            Text(sub, style: sans(12, c: C.sub)),
          ]),
        ),
        GestureDetector(
          onTap: () async {
            if (await konfirmasi(context, 'Keluar dari akun ini?') && context.mounted) keluar(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
                color: C.card.withAlpha(160),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: C.gold.withAlpha(180), width: 1.3)),
            child: Text(badge, style: sans(10.5, w: w7, c: C.gold, ls: 1.2)),
          ),
        ),
      ]);
}

class _Trx extends StatelessWidget {
  final Map t;
  final VoidCallback? cek;
  final bool detail;
  const _Trx(this.t, {this.cek, this.detail = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Box(
          pad: const EdgeInsets.all(12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t['id']}', style: sans(14, w: w7)),
                Text('${t['qty']} vote · ${t['peserta']}', style: sans(12, c: C.sub)),
                if (detail) Text('${tgl(wib(t['waktu']))} · ${jam(wib(t['waktu']))}', style: sans(11, c: C.muted)),
                if (t['status'] == 'pending' && cek != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: C.cyan.withAlpha(150)),
                        foregroundColor: C.cyan,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: cek,
                      child: Text('Cek status', style: sans(12, w: w6, c: C.cyan)),
                    ),
                  ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(rp(nn(t['total'])), style: sans(14, w: w7)),
              const SizedBox(height: 4),
              statusPill('${t['status']}'),
            ]),
          ]),
        ),
      );
}

// ---------------------------------------------------------------- Dashboard
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardState();
}

class _DashboardState extends State<DashboardScreen> {
  int _v = 0;

  Widget _line(String k, String v) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          Text(k, style: sans(13, c: C.sub)),
          const Spacer(),
          Text(v, style: sans(13, w: w6)),
        ]),
      );

  Widget _stat(String k, num v) => Expanded(
        child: Box(
          pad: const EdgeInsets.all(14),
          child: SizedBox(
            width: double.infinity,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(k, style: sans(12, c: C.sub)),
              const SizedBox(height: 4),
              Text(ribu(v), style: serif(26, c: C.cyan)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => PShell(
        0,
        Loader<(Map, Map)>(
          key: ValueKey(_v),
          load: () async => (await Api.dashboard(), await Api.event()),
          builder: (c, r) {
            final (d, e) = r;
            return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), children: [
              PHead('Dashboard', '${e['nama']}'),
              const SizedBox(height: 16),
              Frame(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(8)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Saldo bersih siap dicairkan', style: sans(12, c: C.sub)),
                    const SizedBox(height: 4),
                    Text(rp(nn(d['bersih'])), style: serif(34)),
                    const SizedBox(height: 8),
                    const Divider(color: Color(0x55FFFFFF), height: 8),
                    _line('Pendapatan kotor', rp(nn(d['kotor']))),
                    _line('MDR QRIS', rp(-nn(d['mdr']))),
                    _line('Komisi platform (${d['komisiPersen'] ?? 10}%)', rp(-nn(d['komisi']))),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [_stat('Suara terjual', nn(d['suara'])), const SizedBox(width: 12), _stat('Transaksi sukses', nn(d['sukses']))]),
              h2('Riwayat transaksi'),
              for (final t in (d['trx'] as List).cast<Map>())
                _Trx(t, cek: () async {
                  try {
                    await Api.status('${t['id']}');
                  } catch (err) {
                    if (mounted) snack(context, '$err');
                  }
                  if (mounted) setState(() => _v++);
                }),
              const SizedBox(height: 6),
              GBtn('Ekspor laporan (Excel/PDF)', () => goTab(context, 4)),
            ]);
          },
        ),
      );
}

// ---------------------------------------------------------------- Kelola Event
class EventScreen extends StatelessWidget {
  const EventScreen({super.key});

  @override
  Widget build(BuildContext context) => PShell(
        1,
        Loader<(Map, List<Peserta>)>(
          load: () async => (await Api.event(), await Api.peserta()),
          builder: (c, r) => _EventForm(r.$1, r.$2),
        ),
      );
}

class _EventForm extends StatefulWidget {
  final Map e;
  final List<Peserta> peserta;
  const _EventForm(this.e, this.peserta);

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  late DateTime buka = wib(widget.e['buka']), tutup = wib(widget.e['tutup']);
  late int harga = nn(widget.e['harga']).toInt();
  late bool freeze = widget.e['freeze'] == true;
  late String status = '${widget.e['status']}';
  late List<String> kategori = List<String>.from(widget.e['kategori'] ?? []);
  late List<Map> paket = (widget.e['paket'] as List).map((x) => {...(x as Map)}).toList();
  final rename = <String, String>{};
  bool busy = false;

  Future<DateTime?> _pilih(DateTime init) async {
    final d = await showDatePicker(context: context, initialDate: init, firstDate: DateTime(2024), lastDate: DateTime(2035));
    if (d == null || !mounted) return null;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: init.hour, minute: init.minute));
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _simpan() async {
    setState(() => busy = true);
    try {
      await Api.eventSimpan({
        'buka': isoWib(buka), 'tutup': isoWib(tutup), 'harga': harga, 'freeze': freeze,
        'status': status, 'kategori': kategori, 'paket': paket, 'rename': rename,
      });
      if (mounted) snack(context, 'Perubahan disimpan');
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _baris(String k, String v, VoidCallback f) => InkWell(
        onTap: f,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Text(k, style: sans(13, c: C.sub)),
            const Spacer(),
            Text(v, style: sans(13, w: w6)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final buka_ = status == 'dibuka';
    return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), children: [
      PHead('Kelola Event', '${widget.e['nama']}'),
      const SizedBox(height: 14),
      Frame(
        child: Box(
          r: 8,
          pad: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${widget.e['nama']}', style: serif(18)),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => setState(() => status = buka_ ? 'ditutup' : 'dibuka'),
              child: Pill(buka_ ? 'Voting dibuka' : 'Voting ditutup', buka_ ? C.green : C.amber),
            ),
            const SizedBox(height: 8),
            _baris('Buka voting', '${tgl(buka)} · ${jam(buka)}', () async {
              final x = await _pilih(buka);
              if (x != null) setState(() => buka = x);
            }),
            _baris('Tutup voting', '${tgl(tutup)} · ${jam(tutup)}', () async {
              final x = await _pilih(tutup);
              if (x != null) setState(() => tutup = x);
            }),
            _baris('Harga per vote', rp(harga), () async {
              final v = await formDialog(context, 'Harga per vote', [('Harga (Rp)', '$harga')]);
              if (v != null && int.tryParse(v[0]) != null) setState(() => harga = int.parse(v[0]));
            }),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Box(
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mode Freeze', style: sans(14, w: w6)),
              Text('Sembunyikan suara 2 jam terakhir', style: sans(12, c: C.sub)),
            ]),
          ),
          Switch(value: freeze, activeColor: C.green, onChanged: (v) => setState(() => freeze = v)),
        ]),
      ),
      Row(children: [
        Expanded(child: h2('Kategori')),
        TextButton(
          onPressed: () async {
            final v = await formDialog(context, 'Tambah kategori', [('Nama kategori', '')]);
            if (v != null && v[0].isNotEmpty) setState(() => kategori.add(v[0]));
          },
          child: Text('+ Tambah', style: sans(13, w: w6, c: C.cyan)),
        ),
      ]),
      for (final (i, k) in kategori.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Box(
            pad: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(k, style: sans(14, w: w6)),
                  Text('${widget.peserta.where((p) => p.kategori == k).length} peserta', style: sans(11, c: C.sub)),
                ]),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18, color: C.sub),
                onPressed: () async {
                  final v = await formDialog(context, 'Ubah kategori', [('Nama kategori', k)]);
                  if (v != null && v[0].isNotEmpty && v[0] != k) {
                    setState(() {
                      rename[k] = v[0];
                      kategori[i] = v[0];
                    });
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 18, color: C.red),
                onPressed: () => setState(() => kategori.removeAt(i)),
              ),
            ]),
          ),
        ),
      h2('Paket vote'),
      Row(children: [
        for (final (i, pk) in paket.indexed)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == paket.length - 1 ? 0 : 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final v = await formDialog(context, 'Ubah paket', [('Jumlah vote', '${pk['vote']}'), ('Harga (Rp)', '${pk['harga']}')]);
                  if (v != null && int.tryParse(v[0]) != null && int.tryParse(v[1]) != null) {
                    setState(() => paket[i] = {'vote': int.parse(v[0]), 'harga': int.parse(v[1])});
                  }
                },
                child: Box(
                  r: 12,
                  pad: const EdgeInsets.all(10),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${pk['vote']} vote', style: sans(11, c: C.sub)),
                      Text(rp(nn(pk['harga'])), style: sans(13, w: w7, c: C.cyan)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 18),
      GBtn(busy ? 'Menyimpan…' : 'Simpan perubahan', busy ? null : _simpan),
    ]);
  }
}

// ---------------------------------------------------------------- Kelola Peserta
class PesertaAdminScreen extends StatefulWidget {
  const PesertaAdminScreen({super.key});

  @override
  State<PesertaAdminScreen> createState() => _PesertaAdminState();
}

class _PesertaAdminState extends State<PesertaAdminScreen> {
  int _v = 0;
  final cari = TextEditingController();
  String q = '';

  @override
  void dispose() {
    cari.dispose();
    super.dispose();
  }

  Future<void> _form(Peserta? p) async {
    final v = await formDialog(context, p == null ? 'Tambah peserta' : 'Ubah peserta',
        [('Nama tim', p?.nama ?? ''), ('Asal sekolah', p?.sekolah ?? ''), ('Kategori', p?.kategori ?? '')]);
    if (v == null || v[0].isEmpty) return;
    try {
      await Api.pesertaSimpan({'id': p?.id ?? '', 'nama': v[0], 'sekolah': v[1], 'kategori': v[2]});
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
    if (mounted) setState(() => _v++);
  }

  Future<void> _impor() async {
    final v = await formDialog(context, 'Impor peserta', [('Tempel CSV: nama,sekolah,kategori (satu tim per baris)', '')]);
    if (v == null || v[0].isEmpty) return;
    try {
      final n = await Api.pesertaImpor(v[0]);
      if (mounted) snack(context, '$n peserta ditambahkan');
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
    if (mounted) setState(() => _v++);
  }

  @override
  Widget build(BuildContext context) => PShell(
        2,
        Loader<List<Peserta>>(
          key: ValueKey(_v),
          load: Api.peserta,
          builder: (c, all) {
            final list = all.where((p) => '${p.nama} ${p.sekolah}'.toLowerCase().contains(q.toLowerCase())).toList();
            return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), children: [
              PHead('Kelola Peserta', 'Total ${all.length} peserta'),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(flex: 3, child: GBtn('+ Tambah peserta', () => _form(null), h: 48)),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: GBtn('Impor CSV', _impor, outline: true, h: 48)),
              ]),
              const SizedBox(height: 12),
              tf(cari, 'Cari nama tim atau sekolah', onChanged: (v) => setState(() => q = v), prefix: const Icon(Icons.search, size: 20, color: C.muted)),
              const SizedBox(height: 12),
              for (final p in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Box(
                    pad: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                    child: Row(children: [
                      Avatar(p.inisial, 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.nama, style: sans(14, w: w6)),
                          Text('NO. ${p.no} · ${p.sekolah}', style: sans(11, c: C.sub)),
                        ]),
                      ),
                      IconButton(icon: const Icon(Icons.edit_outlined, size: 18, color: C.sub), onPressed: () => _form(p)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: C.red),
                        onPressed: () async {
                          if (!await konfirmasi(context, 'Hapus ${p.nama}?')) return;
                          await Api.pesertaHapus(p.id);
                          if (mounted) setState(() => _v++);
                        },
                      ),
                    ]),
                  ),
                ),
            ]);
          },
        ),
      );
}

// ---------------------------------------------------------------- Transaksi
class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiState();
}

class _TransaksiState extends State<TransaksiScreen> {
  String f = 'semua', q = '';
  int _v = 0;
  bool busy = false;
  final cari = TextEditingController();

  @override
  void dispose() {
    cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PShell(
        3,
        Loader<(Map, List<Map>)>(
          key: ValueKey('$f|$_v'),
          load: () async => (await Api.dashboard(), await Api.transaksi(f)),
          builder: (c, r) {
            final (d, all) = r;
            final list = all.where((t) => '${t['id']} ${t['peserta']}'.toLowerCase().contains(q.toLowerCase())).toList();
            final pend = nn(d['pending']).toInt();
            return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), children: [
              PHead('Transaksi', '${ribu(nn(d['sukses']))} sukses · $pend pending'),
              const SizedBox(height: 14),
              tf(cari, 'Cari nomor order atau nama', onChanged: (v) => setState(() => q = v), prefix: const Icon(Icons.search, size: 20, color: C.muted)),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final (k, l) in const [('semua', 'Semua'), ('success', 'Success'), ('pending', 'Pending'), ('expired', 'Expired')])
                    Padding(padding: const EdgeInsets.only(right: 8), child: Chip2(l, f == k, onTap: () => setState(() => f = k))),
                ]),
              ),
              const SizedBox(height: 14),
              for (final t in list)
                _Trx(t, detail: true, cek: () async {
                  try {
                    await Api.status('${t['id']}');
                  } catch (e) {
                    if (mounted) snack(context, '$e');
                  }
                  if (mounted) setState(() => _v++);
                }),
              if (pend > 0)
                Box(
                  color: C.amber.withAlpha(22),
                  border: C.amber.withAlpha(150),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('$pend transaksi masih pending', style: sans(14, w: w6)),
                      Text('Sinkronkan ulang dengan payment gateway', style: sans(12, c: C.sub)),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 170,
                        child: GBtn(busy ? 'Menyinkronkan…' : 'Cek semua status', busy ? null : () async {
                          setState(() => busy = true);
                          try {
                            await Api.sinkron();
                          } catch (e) {
                            if (mounted) snack(context, '$e');
                          }
                          if (mounted) {
                            setState(() {
                              busy = false;
                              _v++;
                            });
                          }
                        }, h: 40),
                      ),
                    ]),
                  ),
                ),
            ]);
          },
        ),
      );
}

// ---------------------------------------------------------------- Laporan
class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanState();
}

class _LaporanState extends State<LaporanScreen> {
  String jenis = 'rekap', kat = 'Semua';
  final formats = <String>{'pdf', 'xlsx'};
  late DateTime dari = DateTime.now().subtract(const Duration(days: 3)), sampai = DateTime.now();
  bool busy = false;

  static const _nm = {'pdf': 'PDF', 'xlsx': 'Excel', 'csv': 'CSV'};

  Future<void> _unduh() async {
    if (formats.isEmpty) {
      snack(context, 'Pilih minimal satu format file.');
      return;
    }
    setState(() => busy = true);
    try {
      for (final f in formats) {
        final r = await Api.laporan(
            jenis: jenis, kategori: kat, format: f, dari: isoWib(DateTime(dari.year, dari.month, dari.day)),
            sampai: isoWib(DateTime(sampai.year, sampai.month, sampai.day, 23, 59)));
        final ok = await simpanFile(Uint8List.fromList(base64Decode('${r['data']}')), '${r['nama']}', '${r['mime']}');
        if (!ok && mounted) {
          snack(context, 'Pengunduhan file tersedia di versi web.');
          break;
        }
      }
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _jenis(String k, String t, String s) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GestureDetector(
          onTap: () => setState(() => jenis = k),
          child: Box(
            border: jenis == k ? C.cyan : null,
            bw: jenis == k ? 1.5 : 1,
            child: Row(children: [
              Icon(jenis == k ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: jenis == k ? C.cyan : C.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t, style: sans(14, w: w6)),
                  Text(s, style: sans(12, c: C.sub)),
                ]),
              ),
            ]),
          ),
        ),
      );

  Future<void> _tgl(bool awal) async {
    final x = await showDatePicker(context: context, initialDate: awal ? dari : sampai, firstDate: DateTime(2024), lastDate: DateTime(2035));
    if (x != null) setState(() => awal ? dari = x : sampai = x);
  }

  Widget _tglBox(String k, DateTime d, bool awal) => Expanded(
        child: InkWell(
          onTap: () => _tgl(awal),
          borderRadius: BorderRadius.circular(12),
          child: Box(
            r: 12,
            child: SizedBox(
              width: double.infinity,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(k, style: sans(11, c: C.sub)),
                Text(tgl(d), style: sans(14, w: w6)),
              ]),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => PShell(
        4,
        Loader<Map>(
          load: Api.event,
          builder: (c, e) {
            final cats = ['Semua', ...List<String>.from(e['kategori'] ?? [])];
            final fmt = formats.isEmpty ? '-' : formats.map((x) => _nm[x]).join(' + ');
            return ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 12), children: [
              const PHead('Ekspor Laporan', 'Rekap suara dan transaksi keuangan'),
              lbl('Jenis laporan'),
              _jenis('rekap', 'Rekap suara per kategori', 'Hasil akhir suara tiap peserta'),
              _jenis('rincian', 'Rincian transaksi keuangan', 'Semua pembayaran dan biaya gateway'),
              lbl('Kategori'),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final k in cats) Chip2(k, kat == k, onTap: () => setState(() => kat = k))]),
              lbl('Format file'),
              Row(children: [
                for (final (k, t, s) in const [('pdf', 'PDF', 'Dokumen cetak'), ('xlsx', 'Excel', 'Data olah'), ('csv', 'CSV', 'Data mentah')])
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: k == 'csv' ? 0 : 8),
                      child: GestureDetector(
                        onTap: () => setState(() => formats.contains(k) ? formats.remove(k) : formats.add(k)),
                        child: Box(
                          r: 12,
                          border: formats.contains(k) ? C.cyan : null,
                          bw: formats.contains(k) ? 1.5 : 1,
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Text(t, style: serif(16)),
                                const Spacer(),
                                if (formats.contains(k)) const Icon(Icons.check_circle, size: 16, color: C.green),
                              ]),
                              Text(s, style: sans(10.5, c: C.sub)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]),
              lbl('Rentang waktu'),
              Row(children: [_tglBox('Dari', dari, true), const SizedBox(width: 10), _tglBox('Sampai', sampai, false)]),
              const SizedBox(height: 14),
              Box(
                child: SizedBox(
                  width: double.infinity,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Ringkasan unduhan', style: sans(12, c: C.sub)),
                    const SizedBox(height: 4),
                    Text('${jenis == 'rekap' ? 'Rekap suara' : 'Rincian transaksi'} · $fmt · ${kat == 'Semua' ? 'Semua kategori' : kat}',
                        style: sans(13, w: w6)),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              GBtn(busy ? 'Menyiapkan…' : 'Unduh laporan', busy ? null : _unduh),
            ]);
          },
        ),
      );
}
