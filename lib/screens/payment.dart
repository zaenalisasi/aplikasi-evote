import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../save_file.dart';
import '../ui.dart';
import 'status.dart';

String _s(Object? v) => v == null ? '' : '$v';

/// Gambar string QR menjadi PNG (latar putih + margin) untuk diunduh.
Future<Uint8List> _qrPng(String data) async {
  const s = 640.0, m = 48.0;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawRect(const Rect.fromLTWH(0, 0, s, s), Paint()..color = Colors.white);
  canvas.translate(m, m);
  QrPainter(data: data, version: QrVersions.auto, gapless: true)
      .paint(canvas, const Size(s - 2 * m, s - 2 * m));
  final img = await rec.endRecording().toImage(s.toInt(), s.toInt());
  final bd = await img.toByteData(format: ui.ImageByteFormat.png);
  return bd!.buffer.asUint8List();
}

class PaymentScreen extends StatelessWidget {
  final String peserta;
  final int qty;
  final Map order;
  const PaymentScreen(this.peserta, this.qty, this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final id = '${order['id']}';
    final qr = _s(order['qr']), png = _s(order['qrPng']);

    // Server mengirim string QR (digambar di sini) atau gambar PNG base64 dari Midtrans.
    final Widget gambar = qr.isNotEmpty
        ? QrImageView(data: qr, size: 220, backgroundColor: Colors.white)
        : png.isNotEmpty
            ? Image.memory(base64Decode(png), width: 220, height: 220, fit: BoxFit.contain)
            : SizedBox(width: 220, height: 220, child: Center(child: Text('QR tidak tersedia', style: sans(13, c: Colors.black54))));

    Future<void> unduh() async {
      var ok = false;
      try {
        final bytes = png.isNotEmpty ? base64Decode(png) : await _qrPng(qr);
        ok = await simpanFile(bytes, 'QRIS-$id.png', 'image/png');
      } catch (_) {}
      if (context.mounted) {
        snack(context, ok
            ? 'QR diunduh. Buka dari unduhan/galeri lalu pindai di aplikasi bank atau e-wallet.'
            : 'Tangkap layar untuk menyimpan kode QR');
      }
    }

    return Shell(
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        GBtn('Saya sudah bayar',
            () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StatusScreen(id)))),
        const SizedBox(height: 10),
        GBtn('Unduh QR', unduh, outline: true),
      ]),
      child: Column(children: [
        const TopBar('Bayar dengan QRIS'),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
            Box(
              r: 20,
              pad: const EdgeInsets.all(22),
              child: SizedBox(
                width: double.infinity,
                child: Column(children: [
                  Frame(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                      child: gambar,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Total pembayaran', style: sans(12, c: C.sub)),
                  Text(rp(nn(order['total'])), style: serif(36, c: C.cyan)),
                  const SizedBox(height: 10),
                  Countdown(
                    end: DateTime.parse('${order['kedaluwarsa']}'),
                    builder: (d) => Pill('Bayar dalam ${two(d.inMinutes)}:${two(d.inSeconds % 60)}', C.red),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: Text('$qty vote · $peserta', style: sans(12, c: C.sub))),
              Text(id, style: sans(12, w: w7)),
            ]),
            const SizedBox(height: 12),
            Text(
              'Buka aplikasi mobile banking atau e-wallet, pilih Scan QR, lalu arahkan ke kode di atas. '
              'Suara masuk otomatis setelah pembayaran berhasil.',
              style: sans(12, c: C.sub).copyWith(height: 1.5),
            ),
          ]),
        ),
      ]),
    );
  }
}
