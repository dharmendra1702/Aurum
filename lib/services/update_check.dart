import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config.dart';

class UpdateNote {
  UpdateNote(this.title, this.body, this.link);
  final String title;
  final String body;
  final String? link;
}

class UpdateInfo {
  UpdateInfo({
    required this.latest,
    required this.minimum,
    required this.url,
    required this.message,
    required this.notes,
  });
  final String latest;
  final String minimum;
  final String url;
  final String message;
  final List<UpdateNote> notes;
}

/// Compares "1.2.10" style versions. Returns <0, 0 or >0.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .split('+')
      .first
      .split('.')
      .map((p) => int.tryParse(p.trim()) ?? 0)
      .toList();
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final p = i < x.length ? x[i] : 0;
    final q = i < y.length ? y[i] : 0;
    if (p != q) return p.compareTo(q);
  }
  return 0;
}

/// Only http(s) links from the server are ever opened.
String? safeHttps(Object? v) {
  final s = (v ?? '').toString().trim();
  final u = Uri.tryParse(s);
  return (u != null && u.scheme == 'https' && u.host.isNotEmpty) ? s : null;
}

/// Downloads the public content file. Sends no data from the phone.
class UpdateService {
  static bool get configured => kAdminUrl.isNotEmpty;

  static Future<UpdateInfo> fetch() async {
    final base = kAdminUrl.endsWith('/')
        ? kAdminUrl.substring(0, kAdminUrl.length - 1)
        : kAdminUrl;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8)
      ..userAgent = 'Aurum';
    try {
      final req = await client.getUrl(Uri.parse('$base/api/content'));
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) throw const HttpException('bad status');
      final text = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 10));
      if (text.length > 200000) throw const FormatException('too large');
      final json = jsonDecode(text) as Map<String, dynamic>;
      final cfg = (json['config'] as Map?)?.cast<String, dynamic>() ?? {};
      final notes = <UpdateNote>[];
      for (final a in (json['announcements'] as List? ?? const []).take(10)) {
        if (a is! Map) continue;
        final title = (a['title'] ?? '').toString().trim();
        if (title.isEmpty) continue;
        notes.add(UpdateNote(title, (a['body'] ?? '').toString().trim(),
            safeHttps(a['link'])));
      }
      return UpdateInfo(
        latest: (cfg['latest_version'] ?? '').toString().trim(),
        minimum: (cfg['min_version'] ?? '').toString().trim(),
        url: safeHttps(cfg['update_url']) ?? '',
        message: (cfg['message'] ?? '').toString().trim(),
        notes: notes,
      );
    } finally {
      client.close(force: true);
    }
  }
}
