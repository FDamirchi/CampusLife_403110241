import 'package:campuslife_403110241/core/locale.dart';
import 'package:campuslife_403110241/data/app_store.dart';
import 'package:campuslife_403110241/main.dart';
import 'package:campuslife_403110241/models/entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {SharedPreferences.setMockInitialValues({});AppLocale.english=false;AppLocale.weekStart=0;});
  test('Appearance, locale and first day of week survive backup and restart',()async{
    final store=AppStore();await store.initialize();
    store.updateSettings(locale:'en',systemTheme:true,firstDay:1,setupDone:true,studentNumber:'123');
    await store.flush();final restored=AppStore();await restored.initialize();
    expect(restored.language,'en');expect(restored.followSystemTheme,isTrue);expect(restored.weekStart,1);expect(restored.onboardingDone,isTrue);expect(restored.studentId,'123');
    await restored.importJson(store.exportJson());expect(restored.language,'en');
  });
  test('Cumulative GPA includes archived semesters and weights credits',()async{
    final store=AppStore();await store.initialize();
    final first=store.courses.first;store.upsertCourse(first.copyWith(grade:18));
    store.archiveAndStart('Next',DateTime(2030,1,1),DateTime(2030,6,1));
    store.upsertCourse(Course(id:'next',name:'Next',code:'1',instructor:'I',room:'R',units:3,colorValue:0xFF2563EB,meetings:const [],grade:16));
    expect(store.cumulativeGpa,closeTo(17,0.001));await store.flush();
  });
  testWidgets('Switching language updates direction and date format',(tester)async{
    tester.view.physicalSize=const Size(1200,2500);tester.view.devicePixelRatio=2.5;
    addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);
    final store=AppStore();await store.initialize();await tester.pumpWidget(CampusLifeApp(store:store));await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.text('خانه').last)),TextDirection.rtl);
    store.updateSettings(locale:'en');await tester.pumpAndSettle();
    expect(find.text('Home'),findsWidgets);expect(Directionality.of(tester.element(find.text('Home').last)),TextDirection.ltr);
    expect(dateText(DateTime(2026,12,9)),'2026-12-09');
    store.updateSettings(locale:'fa');await tester.pumpAndSettle();expect(find.text('خانه'),findsWidgets);
  });
}
