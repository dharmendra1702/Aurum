import 'package:flutter_test/flutter_test.dart';
import 'package:aurum/services/update_check.dart';

void main() {
  test('compareVersions', () {
    expect(compareVersions('1.2.0', '1.1.9') > 0, true);
    expect(compareVersions('1.0.0', '1.0.0'), 0);
    expect(compareVersions('1.0', '1.0.1') < 0, true);
    expect(compareVersions('1.10.0', '1.9.0') > 0, true);
    expect(compareVersions('1.0.0+5', '1.0.0'), 0);
    expect(compareVersions('x', '0.0.0'), 0);
  });

  test('safeHttps only allows https links', () {
    expect(safeHttps('https://play.google.com/x'), isNotNull);
    expect(safeHttps('http://a.com'), isNull);
    expect(safeHttps('javascript:alert(1)'), isNull);
    expect(safeHttps(null), isNull);
    expect(safeHttps('https://'), isNull);
  });
}
