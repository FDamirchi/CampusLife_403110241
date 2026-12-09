/// The application has one active language. Set it before building the root app.
abstract final class AppLocale {
  static bool english = false;
  static int weekStart = 0;
}
String tr(String fa, String en) => AppLocale.english ? en : fa;
