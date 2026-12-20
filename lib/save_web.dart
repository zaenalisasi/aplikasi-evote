import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Web: memicu unduhan file di browser.
Future<bool> simpanFile(Uint8List bytes, String nama, String mime) async {
  final blob = web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime));
  final url = web.URL.createObjectURL(blob);
  (web.document.createElement('a') as web.HTMLAnchorElement)
    ..href = url
    ..download = nama
    ..click();
  await Future.delayed(const Duration(seconds: 1));
  web.URL.revokeObjectURL(url);
  return true;
}
