import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/shared/components/components.dart';

void main() {
  test('article timestamps are formatted when they parse', () {
    expect(articleTimestamp('2026-12-26T07:30:00Z'), isNotNull);
    expect(articleTimestamp('2026-12-26T07:30:00Z')!.startsWith('2026-12-26'),
        isTrue);
  });

  test('a missing or broken timestamp is dropped, not sliced', () {
    expect(articleTimestamp(null), isNull);
    expect(articleTimestamp(''), isNull);
    expect(articleTimestamp('26 Dec'), isNull);
    expect(articleTimestamp(42), isNull);
  });
}
