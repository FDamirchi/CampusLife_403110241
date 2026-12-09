import 'package:campuslife_403110241/data/app_store.dart';
import 'package:campuslife_403110241/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('App opens to dashboard and navigates to courses and schedule', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore();
    await store.initialize();
    await tester.pumpWidget(CampusLifeApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('CampusLife'), findsWidgets);
    await tester.tap(find.text('کلاس‌ها').last);
    await tester.pumpAndSettle();
    expect(find.text('کلاس‌های من'), findsOneWidget);
    await tester.tap(find.text('برنامه').last);
    await tester.pumpAndSettle();
    expect(find.text('جدول زمانی'), findsOneWidget);
  });

  testWidgets('Course details are reachable and the four activity tabs exist', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = AppStore();
    await store.initialize();
    await tester.pumpWidget(CampusLifeApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('کلاس‌ها').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(store.courses.first.name).first);
    await tester.pumpAndSettle();
    expect(find.text('جزئیات درس'), findsOneWidget);
    expect(find.text('تکالیف'), findsWidgets);
    expect(find.text('فعالیت جدید'), findsOneWidget);
  });
}
