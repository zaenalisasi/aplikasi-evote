import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';

/// Kontrak endpoint Apps Script (lihat apps_script/Code.gs). Semua respons JSON; error = {error:"pesan"}.
/// GET  ?action=event|peserta|dukungan|status&id=
/// POST {action: order|ulang|batal|cari|struk|login|dashboard|transaksi|sinkron|
///        event_simpan|peserta_simpan|peserta_hapus|peserta_impor|laporan|
///        admin|komisi_simpan|cairkan|event_buat, token, eventId, ...}

int _i(Object? v) => num.tryParse('$v')?.toInt() ?? 0;

/// Sesi login panitia/admin (disimpan di memori).
class Sesi {
  static String token = '', role = '', nama = '', eventId = '';
  static bool get masuk => token.isNotEmpty;
  static void keluar() => token = role = nama = eventId = '';
}

class Peserta {
  final String id, nama, sekolah, kategori;
  final int no, suara, tren;
  final bool hidden;
  int rank;
  Peserta(this.id, this.no, this.nama, this.sekolah, this.kategori, this.suara, this.tren, this.hidden,
      [this.rank = 0]);

  factory Peserta.fromJson(Map j) => Peserta('${j['id']}', _i(j['no']), '${j['nama']}',
      '${j['sekolah'] ?? ''}', '${j['kategori'] ?? ''}', _i(j['suara']), _i(j['tren']), j['hidden'] == true);

  String get inisial {
    final w = nama.trim().split(RegExp(r'\s+'));
    return (w.first[0] + (w.length > 1 ? w[1][0] : '')).toUpperCase();
  }
}

class Papan {
  final List<Peserta> urut;
  final int total;
  final String? ticker;
  final bool freeze;
  Papan(this.urut, this.total, this.ticker, this.freeze);
}

class Api {
  static bool get demo => AppConfig.apiUrl.isEmpty || AppConfig.apiUrl.contains('GANTI_DENGAN');

  /// Event pilihan pengunjung dari link, mis. https://situs/?event=E4
  static final String eventPilihan = Uri.base.queryParameters['event'] ?? '';

  /// Prioritas: event milik akun yang login > event dari link > AppConfig.eventId.
  static String get _ev =>
      Sesi.eventId.isNotEmpty ? Sesi.eventId : (eventPilihan.isNotEmpty ? eventPilihan : AppConfig.eventId);

  static Future<dynamic> _get(String action, [Map<String, String> q = const {}]) async {
    final uri = Uri.parse(AppConfig.apiUrl).replace(queryParameters: {
      'action': action,
      if (_ev.isNotEmpty) 'eventId': _ev,
      ...q,
    });
    return _decode(await http.get(uri).timeout(const Duration(seconds: 25)));
  }

  static Future<dynamic> _post(String action, [Map<String, dynamic> body = const {}]) async =>
      _decode(await http
          .post(Uri.parse(AppConfig.apiUrl),
              headers: {'Content-Type': 'text/plain;charset=utf-8'},
              body: jsonEncode({
                'action': action,
                'token': Sesi.token,
                'eventId': _ev,
                ...body,
              }))
          .timeout(const Duration(seconds: 40)));

  static dynamic _decode(http.Response r) {
    if (r.statusCode != 200) throw Exception('Server membalas HTTP ${r.statusCode}');
    final d = jsonDecode(r.body);
    if (d is Map && d['error'] != null) throw Exception('${d['error']}');
    return d;
  }

  static Future<void> _lag() => Future.delayed(const Duration(milliseconds: 250));

  // ---------------- publik ----------------
  static Future<Map> event() async {
    if (demo) {
      await _lag();
      return {..._Mock.event};
    }
    return await _get('event') as Map;
  }

  /// Berurutan nomor. Saat mode Freeze server mengirim hidden:true dan suara 0.
  static Future<List<Peserta>> peserta() async {
    final List raw;
    if (demo) {
      await _lag();
      final f = _Mock.event['freeze'] == true;
      raw = [for (final p in _Mock.peserta) {...p, if (f) 'hidden': true, if (f) 'suara': 0}];
    } else {
      raw = await _get('peserta') as List;
    }
    final l = raw.map((e) => Peserta.fromJson(e as Map)).toList();
    if (!l.any((p) => p.hidden)) {
      final s = [...l]..sort((a, b) => b.suara.compareTo(a.suara));
      for (var i = 0; i < s.length; i++) {
        s[i].rank = i + 1;
      }
    }
    return l;
  }

  static Future<List<Map>> dukungan() async {
    final List raw;
    if (demo) {
      raw = _Mock.event['freeze'] == true ? [] : _Mock.dukungan;
    } else {
      raw = await _get('dukungan') as List;
    }
    return raw.map((e) => e as Map).toList();
  }

  static Future<Papan> papan() async {
    final l = await peserta();
    List<Map> d = [];
    try {
      d = await dukungan();
    } catch (_) {}
    final freeze = l.any((p) => p.hidden);
    final u = [...l];
    if (!freeze) u.sort((a, b) => b.suara.compareTo(a.suara));
    String? t;
    if (d.isNotEmpty) {
      final pesan = '${d.first['pesan'] ?? ''}'.trim();
      t = '${d.first['nama']} mengirim ${d.first['vote']} vote untuk ${d.first['peserta']}.'
          '${pesan.isEmpty ? '' : ' $pesan'}';
    }
    return Papan(u, u.fold<int>(0, (a, p) => a + p.suara), t, freeze);
  }

  static Future<Map> order({
    required String pid,
    required int qty,
    required String nama,
    required bool anonim,
    required String kontak,
    required String pesan,
  }) async {
    if (demo) {
      await _lag();
      return _Mock.buatOrder(pid, qty, nama.isEmpty || anonim ? 'Anonim' : nama, kontak, pesan);
    }
    return await _post('order',
        {'pid': pid, 'qty': qty, 'nama': nama, 'anonim': anonim, 'kontak': kontak, 'pesan': pesan}) as Map;
  }

  /// Buat QRIS baru dari pesanan lama (peserta, jumlah, kontak sama).
  static Future<Map> ulang(String id) async {
    if (demo) {
      await _lag();
      final t = _Mock.cari(id);
      return _Mock.buatOrder('${t['pid']}', _i(t['qty']), '${t['nama'] ?? 'Anonim'}', '', '');
    }
    return await _post('ulang', {'id': id}) as Map;
  }

  static Future<Map> status(String id) async {
    if (demo) {
      await _lag();
      return _Mock.status(id);
    }
    return await _get('status', {'id': id}) as Map;
  }

  static Future<void> batal(String id) async {
    if (demo) {
      _Mock.cari(id)['status'] = 'expired';
      return;
    }
    await _post('batal', {'id': id});
  }

  static Future<List<Map>> cari(String q) async {
    if (demo) {
      await _lag();
      final s = q.trim().toLowerCase();
      if (s.isEmpty) throw Exception('Isi nomor order, email, atau WhatsApp');
      final l = s.startsWith('ev-')
          ? _Mock.trx.where((t) => '${t['id']}'.toLowerCase() == s).toList()
          : _Mock.trx.take(3).toList();
      if (l.isEmpty) throw Exception('Transaksi tidak ditemukan');
      return l.map(_Mock.publik).toList();
    }
    return (await _post('cari', {'q': q}) as List).map((e) => e as Map).toList();
  }

  static Future<Map> kirimStruk(String id) async {
    if (demo) {
      await _lag();
      return {'ok': true};
    }
    return await _post('struk', {'id': id}) as Map;
  }

  // ---------------- panitia / admin ----------------
  static Future<Map> login(String email, String sandi, String role) async {
    Map r;
    if (demo) {
      await _lag();
      if (email.isEmpty || sandi.isEmpty) throw Exception('Email dan kata sandi wajib diisi');
      r = {'token': 'demo', 'role': role, 'nama': email, 'eventId': role == 'admin' ? '' : 'E1'};
    } else {
      r = await _post('login', {'email': email, 'sandi': sandi, 'role': role}) as Map;
    }
    Sesi.token = '${r['token']}';
    Sesi.role = '${r['role']}';
    Sesi.nama = '${r['nama']}';
    Sesi.eventId = '${r['eventId'] ?? ''}';
    return r;
  }

  static Future<Map> dashboard() async {
    if (demo) {
      await _lag();
      return _Mock.dashboard();
    }
    return await _post('dashboard') as Map;
  }

  static Future<List<Map>> transaksi([String status = 'semua']) async {
    if (demo) {
      await _lag();
      return _Mock.trx.where((t) => status == 'semua' || t['status'] == status).map(_Mock.publik).toList();
    }
    return (await _post('transaksi', {'status': status}) as List).map((e) => e as Map).toList();
  }

  /// Sinkronkan semua pesanan pending dengan payment gateway.
  static Future<int> sinkron() async {
    if (demo) {
      await _lag();
      final p = _Mock.trx.where((t) => t['status'] == 'pending').toList();
      for (final t in p) {
        _Mock.status('${t['id']}', paksa: true);
      }
      return p.length;
    }
    return _i((await _post('sinkron') as Map)['jumlah']);
  }

  static Future<void> eventSimpan(Map<String, dynamic> d) async {
    if (demo) {
      await _lag();
      final r = d['rename'];
      if (r is Map) {
        for (final p in _Mock.peserta) {
          if (r.containsKey(p['kategori'])) p['kategori'] = r[p['kategori']];
        }
      }
      _Mock.event.addAll({...d}..remove('rename'));
      return;
    }
    await _post('event_simpan', d);
  }

  static Future<void> pesertaSimpan(Map<String, dynamic> d) async {
    if (demo) {
      await _lag();
      _Mock.simpanPeserta(d);
      return;
    }
    await _post('peserta_simpan', d);
  }

  static Future<void> pesertaHapus(String id) async {
    if (demo) {
      _Mock.peserta.removeWhere((p) => p['id'] == id);
      return;
    }
    await _post('peserta_hapus', {'id': id});
  }

  /// Baris CSV: nama,sekolah,kategori. Mengembalikan jumlah peserta yang ditambahkan.
  static Future<int> pesertaImpor(String csv) async {
    if (demo) {
      var n = 0;
      for (final line in const LineSplitter().convert(csv)) {
        final c = line.split(',').map((e) => e.trim()).toList();
        if (c.isEmpty || c[0].isEmpty) continue;
        _Mock.simpanPeserta({'id': '', 'nama': c[0], 'sekolah': c.length > 1 ? c[1] : '', 'kategori': c.length > 2 ? c[2] : ''});
        n++;
      }
      return n;
    }
    return _i((await _post('peserta_impor', {'csv': csv}) as Map)['jumlah']);
  }

  /// Mengembalikan {nama, mime, data(base64)}.
  static Future<Map> laporan(
      {required String jenis, required String kategori, required String format, required String dari, required String sampai}) async {
    if (demo) {
      await _lag();
      return _Mock.laporan(jenis, kategori);
    }
    return await _post('laporan',
        {'jenis': jenis, 'kategori': kategori, 'format': format, 'dari': dari, 'sampai': sampai}) as Map;
  }

  static Future<Map> admin() async {
    if (demo) {
      await _lag();
      return _Mock.admin();
    }
    return await _post('admin') as Map;
  }

  static Future<void> komisiSimpan(num persen) async {
    if (demo) {
      _Mock.komisi = persen;
      return;
    }
    await _post('komisi_simpan', {'persen': persen});
  }

  static Future<void> cairkan(String eventId) async {
    if (demo) {
      await _lag();
      _Mock.cairkan(eventId);
      return;
    }
    await _post('cairkan', {'target': eventId});
  }

  static Future<void> eventBuat(String nama) async {
    if (demo) {
      await _lag();
      _Mock.events.add({'id': 'E${_Mock.events.length + 1}', 'nama': nama, 'status': 'ditutup', 'siap': 0});
      return;
    }
    await _post('event_buat', {'nama': nama});
  }
}

/// Data contoh untuk mode demo (tanpa backend).
class _Mock {
  static DateTime utc(int d, int h, int m) => DateTime.utc(2026, 12, d, h, m);
  static final tutup = DateTime.now().add(const Duration(days: 3, hours: 12, minutes: 45, seconds: 8));
  static num komisi = 10;
  static int seq = 425, sukses = 3912, kotor = 86400000;

  static final event = <String, dynamic>{
    'id': 'E1',
    'nama': 'Nusantara Marching Festival 2027',
    'tagline': 'Dukung peserta favoritmu. Setiap suara menentukan juara.',
    'buka': utc(21, 1, 0).toIso8601String(),
    'tutup': tutup.toUtc().toIso8601String(),
    'harga': 2000,
    'status': 'dibuka',
    'freeze': false,
    'wa': '',
    'kategori': ['Best Drum Major', 'Best Visual', 'Juara Favorit'],
    'paket': [
      {'vote': 1, 'harga': 2000},
      {'vote': 10, 'harga': 20000},
      {'vote': 50, 'harga': 90000},
    ],
  };

  static final peserta = <Map<String, dynamic>>[
    {'id': 'P1', 'no': 1, 'nama': 'Cendana Marching Band', 'sekolah': 'SMA Cendana Mandiri', 'kategori': 'Best Visual', 'suara': 11905, 'tren': -1},
    {'id': 'P2', 'no': 2, 'nama': 'Bintang Fajar Color Guard', 'sekolah': 'SMP Bintang Fajar', 'kategori': 'Best Visual', 'suara': 7210, 'tren': 0},
    {'id': 'P3', 'no': 3, 'nama': 'Garuda Muda Drumband', 'sekolah': 'Sekolah Harapan Bangsa', 'kategori': 'Best Drum Major', 'suara': 12480, 'tren': 1},
    {'id': 'P4', 'no': 4, 'nama': 'Nirwana Percussion', 'sekolah': 'SMK Nirwana Utama', 'kategori': 'Juara Favorit', 'suara': 5320, 'tren': -1},
    {'id': 'P5', 'no': 5, 'nama': 'Swara Nusa Corps', 'sekolah': 'SMA Swara Nusantara', 'kategori': 'Best Drum Major', 'suara': 9730, 'tren': 1},
  ];

  static final dukungan = <Map<String, dynamic>>[
    {'nama': 'Budi', 'vote': 25, 'pesan': 'Semangat!', 'pid': 'P1', 'peserta': 'Cendana Marching Band'},
    {'nama': 'Budi', 'vote': 25, 'pesan': 'Semangat Garuda Muda!', 'pid': 'P3', 'peserta': 'Garuda Muda Drumband'},
    {'nama': 'Anonim', 'vote': 10, 'pesan': 'Ayo juara, kalian hebat.', 'pid': 'P3', 'peserta': 'Garuda Muda Drumband'},
  ];

  static Map<String, dynamic> _t(String id, int d, int h, int m, int qty, String ps, String pid, int total, String st) =>
      {'id': id, 'waktu': utc(d, h, m).toIso8601String(), 'qty': qty, 'peserta': ps, 'pid': pid, 'total': total, 'status': st, 'nama': 'Anonim'};

  /// Terbaru di atas.
  static final trx = <Map<String, dynamic>>[
    _t('EV-000425', 19, 7, 10, 25, 'Cendana Marching Band', 'P1', 50000, 'success'),
    _t('EV-000424', 19, 7, 5, 1, 'Bintang Fajar Color Guard', 'P2', 2000, 'success'),
    {
      ..._t('EV-000423', 19, 6, 40, 50, 'Swara Nusa Corps', 'P5', 90000, 'pending'),
      'dibuat': DateTime.now(),
      'kedaluwarsa': DateTime.now().add(const Duration(minutes: 14, seconds: 12)),
    },
    _t('EV-000422', 19, 6, 20, 1, 'Cendana Marching Band', 'P1', 2000, 'success'),
    _t('EV-000421', 19, 5, 55, 10, 'Garuda Muda Drumband', 'P3', 20000, 'success'),
    _t('EV-000420', 18, 13, 41, 10, 'Nirwana Percussion', 'P4', 20000, 'expired'),
  ];

  static Map<String, dynamic> cari(String id) =>
      trx.firstWhere((t) => t['id'] == id, orElse: () => throw Exception('Order tidak ditemukan'));

  static Map publik(Map<String, dynamic> t) => {
        'id': t['id'], 'waktu': t['waktu'], 'qty': t['qty'], 'peserta': t['peserta'],
        'pid': t['pid'], 'total': t['total'], 'status': t['status'],
      };

  static Map buatOrder(String pid, int qty, String nama, String kontak, String pesan) {
    final p = peserta.firstWhere((e) => e['id'] == pid);
    final paket = (event['paket'] as List).cast<Map>().where((x) => x['vote'] == qty);
    final total = paket.isNotEmpty ? paket.first['harga'] as int : qty * (event['harga'] as int);
    final id = 'EV-${(++seq).toString().padLeft(6, '0')}';
    final exp = DateTime.now().add(const Duration(minutes: 15));
    trx.insert(0, {
      'id': id, 'waktu': DateTime.now().toUtc().toIso8601String(), 'qty': qty, 'peserta': p['nama'],
      'pid': pid, 'total': total, 'status': 'pending', 'nama': nama, 'pesan': pesan,
      'dibuat': DateTime.now(), 'kedaluwarsa': exp,
    });
    return {'id': id, 'total': total, 'qr': 'EVOTE-DEMO|$id|$total', 'qrPng': '', 'kedaluwarsa': exp.toUtc().toIso8601String()};
  }

  /// Mode demo: pesanan pending dianggap dibayar ±8 detik setelah dibuat.
  static Map status(String id, {bool paksa = false}) {
    final t = cari(id);
    if (t['status'] == 'pending') {
      final dibuat = t['dibuat'] as DateTime;
      if (paksa || DateTime.now().difference(dibuat) > const Duration(seconds: 8)) {
        t['status'] = 'success';
        final p = peserta.firstWhere((e) => e['id'] == t['pid']);
        p['suara'] = (p['suara'] as int) + (t['qty'] as int);
        dukungan.insert(0, {'nama': t['nama'] ?? 'Anonim', 'vote': t['qty'], 'pesan': t['pesan'] ?? '', 'pid': t['pid'], 'peserta': p['nama']});
        sukses++;
        kotor += t['total'] as int;
      } else if (DateTime.now().isAfter(t['kedaluwarsa'] as DateTime)) {
        t['status'] = 'expired';
      }
    }
    final exp = t['kedaluwarsa'] as DateTime?;
    return {
      ...publik(t), 'metode': 'QRIS',
      'kedaluwarsa': exp?.toUtc().toIso8601String() ?? '',
      'qr': 'EVOTE-DEMO|$id|${t['total']}',
    };
  }

  static Map dashboard() {
    final mdr = (kotor * 0.007).round(), kom = (kotor * komisi / 100).round();
    return {
      'kotor': kotor, 'mdr': mdr, 'komisi': kom, 'komisiPersen': komisi, 'bersih': kotor - mdr - kom,
      'suara': peserta.fold<int>(0, (a, e) => a + (e['suara'] as int)), 'sukses': sukses,
      'pending': trx.where((t) => t['status'] == 'pending').length,
      'trx': trx.take(3).map(publik).toList(),
    };
  }

  static void simpanPeserta(Map d) {
    final id = '${d['id'] ?? ''}';
    if (id.isEmpty) {
      final no = peserta.fold<int>(0, (a, e) => (e['no'] as int) > a ? e['no'] as int : a) + 1;
      peserta.add({'id': 'P${DateTime.now().microsecondsSinceEpoch}', 'no': no, 'nama': d['nama'], 'sekolah': d['sekolah'] ?? '', 'kategori': d['kategori'] ?? '', 'suara': 0, 'tren': 0});
    } else {
      peserta.firstWhere((e) => e['id'] == id).addAll({'nama': d['nama'], 'sekolah': d['sekolah'] ?? '', 'kategori': d['kategori'] ?? ''});
    }
  }

  static Map laporan(String jenis, String kategori) {
    final b = StringBuffer();
    if (jenis == 'rekap') {
      b.writeln('no,nama,kategori,suara');
      for (final p in peserta.where((p) => kategori == 'Semua' || p['kategori'] == kategori)) {
        b.writeln('${p['no']},"${p['nama']}",${p['kategori']},${p['suara']}');
      }
    } else {
      b.writeln('no_order,waktu_utc,peserta,jumlah_vote,total,status');
      for (final t in trx) {
        b.writeln('${t['id']},${t['waktu']},"${t['peserta']}",${t['qty']},${t['total']},${t['status']}');
      }
    }
    return {'nama': 'laporan-$jenis.csv', 'mime': 'text/csv', 'data': base64Encode(utf8.encode(b.toString()))};
  }

  // Super admin
  static final events = <Map<String, dynamic>>[
    {'id': 'E1', 'nama': 'Nusantara Marching Festival 2027', 'status': 'dibuka', 'siap': 77155200},
    {'id': 'E2', 'nama': 'Duta Kampus Nusantara 2027', 'status': 'dibuka', 'siap': 41230000},
    {'id': 'E3', 'nama': 'Lomba Dance Pelajar 2026', 'status': 'selesai', 'siap': 24225000, 'dicairkan': true},
  ];
  static Map<String, dynamic> terakhir = {'tanggal': utc(12, 3, 0).toIso8601String(), 'jumlah': 18000000, 'event': 'Nusantara Marching Festival'};

  static Map admin() => {
        'saldo': events.fold<int>(0, (a, e) => a + (e['siap'] as int)),
        'jumlahEvent': events.length,
        'berjalan': events.where((e) => e['status'] == 'dibuka').length,
        'komisiPersen': komisi,
        'events': events,
        'terakhir': terakhir,
      };

  static void cairkan(String id) {
    final e = events.firstWhere((e) => e['id'] == id);
    terakhir = {'tanggal': DateTime.now().toUtc().toIso8601String(), 'jumlah': e['siap'], 'event': e['nama']};
    e['siap'] = 0;
    e['dicairkan'] = true;
  }
}