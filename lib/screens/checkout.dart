import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'payment.dart';

class CheckoutScreen extends StatelessWidget {
  final Peserta p;
  const CheckoutScreen(this.p, {super.key});

  @override
  Widget build(BuildContext context) => Shell(
        child: Column(children: [
          const TopBar('Pilih Paket Vote'),
          Expanded(child: Loader<Map>(load: Api.event, builder: (c, e) => _Form(p, e))),
        ]),
      );
}

class _Form extends StatefulWidget {
  final Peserta p;
  final Map e;
  const _Form(this.p, this.e);

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  int qty = 10;
  bool anonim = false, busy = false;
  final nama = TextEditingController(), kontak = TextEditingController(), pesan = TextEditingController();

  List<Map> get paket => (widget.e['paket'] as List).cast<Map>();
  int get harga => nn(widget.e['harga']).toInt();
  int hargaPaket(int q) {
    final m = paket.where((x) => nn(x['vote']).toInt() == q);
    return m.isNotEmpty ? nn(m.first['harga']).toInt() : q * harga;
  }

  @override
  void dispose() {
    nama.dispose();
    kontak.dispose();
    pesan.dispose();
    super.dispose();
  }

  Future<void> _bayar() async {
    if (kontak.text.trim().isEmpty) {
      snack(context, 'Isi email atau nomor WhatsApp untuk struk.');
      return;
    }
    setState(() => busy = true);
    try {
      final o = await Api.order(
        pid: widget.p.id,
        qty: qty,
        nama: nama.text.trim(),
        anonim: anonim,
        kontak: kontak.text.trim(),
        pesan: pesan.text.trim(),
      );
      if (!mounted) return;
      await nav(context, PaymentScreen(widget.p.nama, qty, o));
    } catch (err) {
      if (mounted) snack(context, 'Gagal membuat pesanan: $err');
    }
    if (mounted) setState(() => busy = false);
  }

  Widget _step(IconData i, VoidCallback f) => InkWell(
        onTap: f,
        customBorder: const CircleBorder(),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: C.cyan.withAlpha(150))),
          child: Icon(i, size: 18, color: C.cyan),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
            Box(
              pad: const EdgeInsets.all(10),
              child: Row(children: [
                Avatar(widget.p.inisial, 36, big: true),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Kamu vote untuk', style: sans(12, c: C.sub)),
                  Text(widget.p.nama, style: sans(15, w: w6)),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            for (final pk in paket)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => setState(() => qty = nn(pk['vote']).toInt()),
                  child: Box(
                    pad: const EdgeInsets.all(16),
                    r: 14,
                    border: qty == nn(pk['vote']).toInt() ? C.cyan : C.line,
                    bw: qty == nn(pk['vote']).toInt() ? 1.6 : 1,
                    child: Row(children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${pk['vote']} Vote', style: sans(16, w: w6)),
                        if (nn(pk['harga']) < nn(pk['vote']) * harga)
                          Text('Hemat ${rp(nn(pk['vote']) * harga - nn(pk['harga']))}',
                              style: sans(12, w: w6, c: C.green)),
                      ]),
                      const Spacer(),
                      Text(rp(nn(pk['harga'])), style: serif(17, c: C.cyan)),
                    ]),
                  ),
                ),
              ),
            Box(
              pad: const EdgeInsets.all(14),
              child: Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Jumlah lain', style: sans(14, w: w6)),
                  Text('${rp(harga)} per vote', style: sans(12, c: C.sub)),
                ]),
                const Spacer(),
                _step(Icons.remove, () => setState(() => qty = qty > 1 ? qty - 1 : 1)),
                SizedBox(width: 56, child: Center(child: Text('$qty', style: sans(17, w: w7)))),
                _step(Icons.add, () => setState(() => qty = qty < 1000 ? qty + 1 : 1000)),
              ]),
            ),
            lbl('Nama pendukung (opsional)'),
            tf(nama, 'Nama kamu'),
            const SizedBox(height: 6),
            Row(children: [
              SizedBox(
                width: 28,
                child: Checkbox(
                  value: anonim,
                  activeColor: C.blue,
                  side: const BorderSide(color: C.cyan),
                  onChanged: (v) => setState(() => anonim = v ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text('Sembunyikan nama (tampil sebagai Anonim)', style: sans(13, c: C.sub))),
            ]),
            lbl('Email atau No. WhatsApp (untuk struk)'),
            tf(kontak, 'nama@email.com atau 08xxxxxxxxxx', type: TextInputType.emailAddress),
            lbl('Pesan dukungan (opsional)'),
            tf(pesan, 'Tulis semangat singkat', maxLength: 120),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('Total bayar', style: sans(12, c: C.sub)),
              Text(rp(hargaPaket(qty)), style: serif(22, c: C.cyan)),
            ]),
            const SizedBox(width: 16),
            Expanded(child: GBtn(busy ? 'Memproses…' : 'Bayar dengan QRIS', busy ? null : _bayar)),
          ]),
        ),
      ]);
}
