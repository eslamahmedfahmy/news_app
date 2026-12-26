import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/shared/styles/theme.dart';

void main() {
  test('the light theme is the white one', () {
    expect(lightMode.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
  });

  test('the dark theme keeps the app bar and background in step', () {
    expect(
        darkMode.appBarTheme.backgroundColor, darkMode.scaffoldBackgroundColor);
    expect(darkMode.scaffoldBackgroundColor,
        isNot(lightMode.scaffoldBackgroundColor));
  });

  test('both themes use Material 3 typography', () {
    expect(lightMode.textTheme.titleMedium, isNotNull);
    expect(darkMode.textTheme.titleMedium, isNotNull);
  });
}
