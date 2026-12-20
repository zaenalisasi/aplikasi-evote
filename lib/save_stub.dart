import 'dart:typed_data';

/// Platform selain web: belum ada penyimpanan file (kembalikan false).
Future<bool> simpanFile(Uint8List bytes, String nama, String mime) async => false;
