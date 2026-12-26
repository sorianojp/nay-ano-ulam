import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/meal_times.dart';

void main() {
  test('writes the time, also when it is on the night before', () {
    expect(clockLabel(0), '12:00 AM');
    expect(clockLabel(12 * 60 + 5), '12:05 PM');
    expect(clockLabel(18 * 60), '6:00 PM');
    // Two hours before 1:30 AM and 1:00 AM.
    expect(clockLabel(-30), '11:30 PM');
    expect(clockLabel(-60), '11:00 PM');
  });
}
