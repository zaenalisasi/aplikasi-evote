import 'dart:async';
import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'catalog.dart';
import 'checkout.dart';
import 'leaderboard.dart';
import 'payment.dart';

/// Satu layar untuk tiga status pesanan: success, pending, expired.
class StatusScreen extends StatefulWidget {
  final String id;
  const StatusScreen(this.id, {super.key});

  @override
  State<StatusScreen> createState() => _StatusState();
}

class _StatusState extends State<StatusScreen> {
  Map? d;
  Object? err;
  Timer? t;

  @override
  void initState() {
    super.initState();
    _load();
    t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (d == null || d!['status'] == 'pending') _load();
    });
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await Api.status(widget.id);
      if (mounted) {
        setState(() {
          d = r;
          err = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => err = e);
    }
  }

  Widget _row(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Text(k, style: sans(13, c: C.sub)),
          const Spacer(),
          Flexible(child: Text(v, textAlign: TextAlign.right, style: sans(13, w: w6))),
        ]),
      );

  Future<void> _kirim() async {
    try {
      final r = await Api.kirimStruk(widget.id);
      if (mounted) {
        snack(context, r['ok'] == true ? 'Struk dikirim ke email kamu.' : '${r['pesan'] ?? 'Struk hanya bisa dikirim ke email.'}');
      }
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
  }

  Future<void> _qrBaru() async {
    try {
      final o = await Api.ulang(widget.id);
      if (!mounted) return;
      await Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => PaymentScreen('${d!['peserta']}', nn(d!['qty']).toInt(), o)));
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
  }

  Future<void> _gantiPaket() async {
    final l = await Api.peserta();
    final p = l.where((x) => x.id == '${d!['pid']}');
    if (!mounted || p.isEmpty) return;
    await Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CheckoutScreen(p.first)));
  }

  Future<void> _batal() async {
    if (!await konfirmasi(context, 'Batalkan pesanan ${widget.id}?')) return;
    await Api.batal(widget.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('E-Vote', style: serif(22, w: w7)),
        const SizedBox(width: 8),
        Text('LOMBA', style: sans(11, w: w6, c: C.gold, ls: 1.5)),
      ]),
    );
    if (d == null) {
      return Shell(
        child: Column(children: [
          header,
          Expanded(
            child: Center(
              child: err == null
                  ? const CircularProgressIndicator(color: C.cyan)
                  : Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('Gagal memuat status: $err', textAlign: TextAlign.center, style: sans(14, c: C.sub)),
                        const SizedBox(height: 12),
                        LinkBtn('Coba lagi', _load, color: C.cyan),
                      ]),
                    ),
            ),
          ),
        ]),
      );
    }
    final st = '${d!['status']}';
    final warna = statusColor(st);
    final (icon, title, desc) = switch (st) {
      'success' => (
          Icons.check,
          'Pembayaran berhasil',
          '${d!['qty']} vote sudah ditambahkan untuk ${d!['peserta']}. Terima kasih atas dukunganmu.'
        ),
      'pending' => (
          Icons.hourglass_top,
          'Menunggu pembayaran',
          'Selesaikan pembayaran sebelum waktu habis. Suara masuk otomatis setelah terverifikasi.'
        ),
      _ => (
          Icons.close,
          'Pembayaran kedaluwarsa',
          'Waktu pembayaran pesanan ini sudah habis. Belum ada pembayaran yang tercatat.'
        ),
    };
    final tabs = const [('pending', 'Pending'), ('success', 'Success'), ('expired', 'Expired')];

    final Widget isi = switch (st) {
      'success' => Box(
          pad: const EdgeInsets.all(18),
          child: Column(children: [
            Align(alignment: Alignment.centerLeft, child: Text('E-Receipt', style: serif(17))),
            const SizedBox(height: 8),
            _row('No. order', '${d!['id']}'),
            _row('Peserta', '${d!['peserta']}'),
            _row('Jumlah suara', '${d!['qty']} vote'),
            _row('Metode', '${d!['metode'] ?? 'QRIS'}'),
            const Divider(height: 24, color: C.line),
            Row(children: [
              Text('Total', style: sans(14, w: w7)),
              const Spacer(),
              Text(rp(nn(d!['total'])), style: serif(24, c: C.cyan)),
            ]),
          ]),
        ),
      'pending' => Column(children: [
          Frame(
            child: Box(
              pad: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('Sisa waktu pembayaran', style: sans(12, c: C.sub)),
                    const Spacer(),
                    Text('${d!['id']}', style: sans(12, w: w7)),
                  ]),
                  const SizedBox(height: 6),
                  if ('${d!['kedaluwarsa']}'.isNotEmpty)
                    Countdown(
                      end: DateTime.parse('${d!['kedaluwarsa']}'),
                      builder: (r) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${two(r.inMinutes)}:${two(r.inSeconds % 60)}', style: serif(30, c: C.gold)),
                        const SizedBox(height: 6),
                        Bar(r.inSeconds / 900, color: C.gold),
                      ]),
                    ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Box(
            pad: const EdgeInsets.all(16),
            child: Column(children: [
              Align(alignment: Alignment.centerLeft, child: Text('Ringkasan pesanan', style: serif(16))),
              const SizedBox(height: 6),
              _row('Peserta', '${d!['peserta']}'),
              _row('Jumlah suara', '${d!['qty']} vote'),
              _row('Total', rp(nn(d!['total']))),
            ]),
          ),
        ]),
      _ => Column(children: [
          Box(
            pad: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                Text('Pesanan tidak diproses', style: serif(16)),
                const Spacer(),
                statusPill('expired'),
              ]),
              const SizedBox(height: 6),
              _row('No. order', '${d!['id']}'),
              _row('Peserta', '${d!['peserta']}'),
              _row('Jumlah suara', '${d!['qty']} vote'),
              _row('Total', rp(nn(d!['total']))),
            ]),
          ),
          const SizedBox(height: 12),
          Box(
            border: C.amber.withAlpha(150),
            color: C.amber.withAlpha(22),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.warning_amber_rounded, color: C.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Sudah terlanjur membayar?', style: sans(13, w: w6)),
                  const SizedBox(height: 2),
                  Text('Tekan Cek status. Jika dana terpotong, hubungi panitia dengan menyebut nomor order.',
                      style: sans(12, c: C.sub).copyWith(height: 1.4)),
                ]),
              ),
            ]),
          ),
        ]),
    };

    final Widget bawah = switch (st) {
      'success' => Column(mainAxisSize: MainAxisSize.min, children: [
          GBtn('Lihat Leaderboard', () => nav(context, const LeaderboardScreen())),
          const SizedBox(height: 10),
          GBtn('Kirim ulang struk ke email', _kirim, outline: true),
          LinkBtn('Vote lagi', () => Navigator.popUntil(context, (r) => r.isFirst), color: C.cyan),
        ]),
      'pending' => Column(mainAxisSize: MainAxisSize.min, children: [
          GBtn('Tampilkan QRIS lagi', () async {
            await Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => PaymentScreen('${d!['peserta']}', nn(d!['qty']).toInt(), d!)));
          }),
          const SizedBox(height: 10),
          GBtn('Cek status pembayaran', () async {
            await _load();
            if (mounted) snack(context, 'Status diperbarui');
          }, outline: true),
          LinkBtn('Batalkan pesanan', _batal),
        ]),
      _ => Column(mainAxisSize: MainAxisSize.min, children: [
          GBtn('Buat QRIS baru', _qrBaru),
          const SizedBox(height: 10),
          GBtn('Ganti paket vote', _gantiPaket, outline: true),
          LinkBtn(
              'Kembali ke daftar peserta',
              () => Navigator.pushAndRemoveUntil(
                  context, MaterialPageRoute(builder: (_) => const CatalogScreen()), (r) => r.isFirst)),
        ]),
    };

    return Shell(
      bottom: bawah,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), children: [
        header,
        const SizedBox(height: 14),
        Center(child: Hex(icon, warna)),
        Text(title, textAlign: TextAlign.center, style: serif(28)),
        const SizedBox(height: 8),
        Text(desc, textAlign: TextAlign.center, style: sans(14, c: C.sub).copyWith(height: 1.5)),
        const SizedBox(height: 18),
        Seg(tabs, st, accent: statusColor),
        const SizedBox(height: 16),
        isi,
      ]),
    );
  }
}
