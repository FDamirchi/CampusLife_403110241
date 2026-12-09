import 'package:campuslife_403110241/data/app_store.dart';
import 'package:campuslife_403110241/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppStore> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2500);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = AppStore();
    await store.initialize();
    await tester.pumpWidget(CampusLifeApp(store: store));
    await tester.pumpAndSettle();
    return store;
  }

  Finder field(String label) => find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );

  Future<void> tapVisible(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('Save new course without a route lifecycle exception', (tester) async {
    final store = await openApp(tester);
    final previous = store.courses.length;
    await tester.tap(find.text('کلاس‌ها').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('درس جدید'));
    await tester.pumpAndSettle();
    await tester.enterText(field('نام درس'), 'QA course');
    await tester.enterText(field('کد درس'), 'QA101');
    await tapVisible(tester, find.text('ذخیره درس'));
    final confirm = find.text('ذخیره با تداخل');
    if (confirm.evaluate().isNotEmpty) {
      await tapVisible(tester, confirm);
    }
    expect(tester.takeException(), isNull);
    expect(store.courses.length, previous + 1);
    expect(store.courses.where((c) => c.name == 'QA course'), hasLength(1));
    expect(find.text('ذخیره درس'), findsNothing);
  });

  testWidgets('Save new assignment and dismiss editor safely', (tester) async {
    final store = await openApp(tester);
    await tapVisible(tester, find.text('فعالیت جدید').first);
    await tester.enterText(field('عنوان فعالیت'), 'QA assignment');
    await tapVisible(tester, find.text('ذخیره فعالیت'));
    expect(tester.takeException(), isNull);
    expect(store.tasks.where((t) => t.title == 'QA assignment'), hasLength(1));
    expect(find.text('ذخیره فعالیت'), findsNothing);
  });

  testWidgets('Save new event and dismiss editor safely', (tester) async {
    final store = await openApp(tester);
    await tapVisible(tester, find.text('رویداد جدید').first);
    await tester.enterText(field('عنوان رویداد'), 'QA event');
    await tapVisible(tester, find.text('ذخیره رویداد'));
    expect(tester.takeException(), isNull);
    expect(store.events.where((e) => e.title == 'QA event'), hasLength(1));
    expect(find.text('ذخیره رویداد'), findsNothing);
  });
}
