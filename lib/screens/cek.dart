import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api.dart';
import '../ui.dart';
import 'status.dart';

class CekScreen extends StatefulWidget {
  const CekScreen({super.key});

  @override
  State<CekScreen> createState() => _CekState();
}

class _CekState extends State<CekScreen> {
  final q = TextEditingController();
  List<Map> hasil = [];
  bool busy = false;
  String? err;

  @override
  void dispose() {
    q.dispose();
    super.dispose();
  }

  Future<void> _cari() async {
    setState(() {
      busy = true;
      err = null;
    });
    try {
      final r = await Api.cari(q.text);
      if (mounted) setState(() => hasil = r);
    } catch (e) {
      if (mounted) {
        setState(() {
          hasil = [];
          err = '$e'.replaceFirst('Exception: ', '');
        });
      }
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _wa() async {
    try {
      final e = await Api.event();
      final wa = '${e['wa'] ?? ''}';
      if (wa.isEmpty) {
        if (mounted) snack(context, 'Nomor WhatsApp panitia belum diatur.');
        return;
      }
      await launchUrl(Uri.parse('https://wa.me/$wa'), mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) snack(context, '$e');
    }
  }

  String _aksi(String st) =>
      st == 'success' ? 'Lihat e-receipt' : st == 'pending' ? 'Lanjutkan pembayaran' : 'Buat QRIS baru';

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(children: [
          const TopBar('Cek Transaksi'),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
              Text('Masukkan nomor order, email, atau No. WhatsApp yang kamu pakai saat vote.',
                  style: sans(13, c: C.sub).copyWith(height: 1.4)),
              lbl('Nomor order atau email/WhatsApp'),
              tf(q, 'EV-000421'),
              const SizedBox(height: 14),
              GBtn(busy ? 'Mencari…' : 'Cari transaksi', busy ? null : _cari),
              if (err != null)
                Padding(padding: const EdgeInsets.only(top: 14), child: Text(err!, style: sans(13, c: C.red))),
              const SizedBox(height: 14),
              for (final t in hasil)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => nav(context, StatusScreen('${t['id']}')),
                    child: Box(
                      child: Column(children: [
                        Row(children: [
                          Text('${t['id']}', style: sans(14, w: w7)),
                          const Spacer(),
                          statusPill('${t['status']}'),
                        ]),
                        const SizedBox(height: 4),
                        Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('${t['qty']} vote · ${t['peserta']}', style: sans(12, c: C.sub)),
                              Text('${tgl(wib(t['waktu']))} · ${jam(wib(t['waktu']))}', style: sans(11, c: C.muted)),
                            ]),
                          ),
                          Text(rp(nn(t['total'])), style: sans(15, w: w7)),
                        ]),
                        const Divider(height: 18, color: C.line),
                        Row(children: [
                          Text(_aksi('${t['status']}'), style: sans(13, w: w6, c: C.cyan)),
                          const Spacer(),
                          const Icon(Icons.chevron_right, size: 18, color: C.muted),
                        ]),
                      ]),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Text('Tidak menemukan pesananmu? Hubungi panitia', style: sans(12, c: C.sub)),
              const SizedBox(height: 12),
              GBtn('Hubungi panitia lewat WhatsApp', _wa, outline: true),
            ]),
          ),
        ]),
      );
}
