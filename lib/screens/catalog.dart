import 'package:flutter/material.dart';
import '../api.dart';
import '../ui.dart';
import 'checkout.dart';
import 'profile.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogState();
}

class _CatalogState extends State<CatalogScreen> {
  String q = '', kat = 'Semua';
  List<Peserta> _shown = [];
  final sc = TextEditingController();

  @override
  void dispose() {
    sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Shell(
        bottom: GBtn('Vote Sekarang', () {
          if (_shown.isNotEmpty) nav(context, CheckoutScreen(_shown.first));
        }),
        child: Column(children: [
          const TopBar('Peserta'),
          Expanded(
            child: Loader<(Map, List<Peserta>)>(
              load: () async => (await Api.event(), await Api.peserta()),
              builder: (c, r) {
                final (e, all) = r;
                final cats = ['Semua', ...List<String>.from(e['kategori'] ?? [])];
                final list = all
                    .where((p) =>
                        (kat == 'Semua' || p.kategori == kat) &&
                        '${p.nama} ${p.sekolah}'.toLowerCase().contains(q.toLowerCase()))
                    .toList();
                _shown = list;
                return ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
                  tf(sc, 'Cari nama tim atau asal sekolah',
                      onChanged: (v) => setState(() => q = v),
                      prefix: const Icon(Icons.search, size: 20, color: C.muted)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView(scrollDirection: Axis.horizontal, children: [
                      for (final k in cats)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Chip2(k, kat == k, onTap: () => setState(() => kat = k)),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(child: Text('Peserta tidak ditemukan.', style: sans(14, c: C.muted))),
                    ),
                  for (final p in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => nav(context, ProfileScreen(p)),
                        child: Box(
                          pad: const EdgeInsets.all(12),
                          child: Row(children: [
                            Avatar(p.inisial, 48),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('NO. ${p.no}', style: sans(11, w: w7, c: C.gold, ls: 1)),
                                Text(p.nama, style: sans(15, w: w6)),
                                Text(p.sekolah, style: sans(12, c: C.sub)),
                              ]),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(width: 66, child: GBtn('Vote', () => nav(context, CheckoutScreen(p)), h: 40)),
                          ]),
                        ),
                      ),
                    ),
                ]);
              },
            ),
          ),
        ]),
      );
}
