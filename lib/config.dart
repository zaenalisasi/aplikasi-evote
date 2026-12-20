class AppConfig {
  /// URL web app Apps Script (berakhiran /exec). Isi lewat:
  /// flutter run --dart-define=API_URL=https://script.google.com/macros/s/ID_DEPLOYMENT/exec
  /// Selama masih placeholder (GANTI_DENGAN...), aplikasi jalan di MODE DEMO dengan data contoh.
  static const apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://script.google.com/macros/s/AKfycbyyWi5QXKfsXIDnm_9f-eD23astbS68WI9oERhUyxRsbgcScQQ_rgRewJsahrNg-Ym7TQ/exec',
  );

  /// ID event (kolom id di sheet Event, mis. E1). Kosong = event yang sedang dibuka.
  static const eventId = String.fromEnvironment('EVENT_ID', defaultValue: '');

  /// 'tv' / 'leaderboard' / 'login' untuk langsung membuka layar itu (kiosk/proyektor/panitia).
  static const startScreen = String.fromEnvironment('START_SCREEN', defaultValue: '');
}
