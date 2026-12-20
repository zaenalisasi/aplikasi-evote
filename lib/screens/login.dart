import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'admin.dart';
import 'panitia.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginState();
}

class _LoginState extends State<LoginScreen> {
  String role = 'panitia';
  final email = TextEditingController(), sandi = TextEditingController();
  bool lihat = false, busy = false;
  String? err;

  @override
  void dispose() {
    email.dispose();
    sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await Api.login(email.text.trim(), sandi.text, role);
      if (!mounted) return;
      await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => role == 'admin' ? const AdminScreen() : const DashboardScreen()));
      return;
    } catch (e) {
      err = '$e'.replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Shell(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          Row(children: [
            if (Navigator.canPop(context)) CircleBtn(Icons.arrow_back, () => Navigator.pop(context)) else const SizedBox(width: 44),
            const Spacer(),
            Text('E-Vote', style: serif(22, w: w7)),
            const SizedBox(width: 8),
            Text('LOMBA', style: sans(11, w: w6, c: C.gold, ls: 1.5)),
            const Spacer(),
            const SizedBox(width: 44),
          ]),
          const SizedBox(height: 20),
          const Center(child: Hex(Icons.shield_outlined, C.cyan, s: 110)),
          const SizedBox(height: 6),
          Text(role == 'admin' ? 'Masuk Admin' : 'Masuk Panitia', textAlign: TextAlign.center, style: serif(28)),
          const SizedBox(height: 6),
          Text(role == 'admin' ? 'Kelola semua event di platform.' : 'Kelola event, peserta, dan laporan pendapatan.',
              textAlign: TextAlign.center, style: sans(13, c: C.sub)),
          const SizedBox(height: 18),
          Seg(const [('panitia', 'Panitia'), ('admin', 'Admin')], role, onTap: (k) => setState(() => role = k)),
          lbl('Email'),
          tf(email, 'panitia@event.id', type: TextInputType.emailAddress),
          lbl('Kata sandi'),
          tf(sandi, '••••••••',
              obscure: !lihat,
              suffix: IconButton(
                icon: Icon(lihat ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: C.muted),
                onPressed: () => setState(() => lihat = !lihat),
              )),
          Align(
            alignment: Alignment.centerRight,
            child: LinkBtn('Lupa kata sandi?', () => snack(context, 'Hubungi admin platform untuk mengatur ulang kata sandi.'), color: C.cyan),
          ),
          if (err != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(err!, style: sans(13, c: C.red))),
          GBtn(busy ? 'Memproses…' : 'Masuk', busy ? null : _masuk),
          if (Api.demo)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('Mode demo: isi email dan kata sandi apa saja.', textAlign: TextAlign.center, style: sans(12, c: C.muted)),
            ),
          const SizedBox(height: 18),
          Box(
            child: Row(children: [
              const Icon(Icons.shield_outlined, size: 20, color: C.cyan),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Akun dilindungi', style: sans(13, w: w6)),
                  Text('Percobaan masuk dibatasi demi keamanan.', style: sans(12, c: C.sub)),
                ]),
              ),
            ]),
          ),
        ]),
      );
}
