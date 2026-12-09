import 'package:campuslife_403110241/core/persian_dates.dart';
import 'package:campuslife_403110241/core/reminders.dart';
import 'package:campuslife_403110241/data/app_store.dart';
import 'package:campuslife_403110241/models/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Persian New Year and leap-year round trip', () {
    expect(PersianDate.fromDate(DateTime(2024, 3, 20)).toString(), '1403/01/01');
    expect(PersianDate.fromDate(DateTime(2025, 3, 21)).toString(), '1404/01/01');
    expect(const PersianDate(1403, 12, 1).daysInMonth, 30);
    expect(const PersianDate(1404, 12, 1).daysInMonth, 29);
    for (var y=2020;y<2100;y++) { for(var m=1;m<=12;m++) { final d=DateTime(y,m,15); expect(PersianDate.fromDate(d).toDate(),d); } }
  });
  test('Task extensions and checklist are retained across JSON', () {
    final t=AcademicTask(id:'x',courseId:'c1',title:'A',kind:'assignment',deadline:DateTime(2030,1,1),items:const [ChecklistItem('A',done:true),ChecklistItem('B')]);
    final updated=t.copyWith(deadline:DateTime(2030,1,3),originalDeadline:t.deadline,extensions:[DeadlineExtension(DateTime(2030,1,3),'reason')]);
    final restored=AcademicTask.fromJson(updated.toJson());
    expect(restored.initialDeadline,t.deadline);
    expect(restored.extensions.single.reason,'reason');
    expect(restored.progress,.5);
    expect(restored.copyWith(done:true).status,'تکمیل‌شده');
  });
  test('Archive keeps old tasks and new term starts empty; backup restores archives', () async {
    final store=AppStore();await store.initialize();final oldCount=store.tasks.length;
    store.archiveAndStart('Next',DateTime(2030,1,1),DateTime(2030,5,1));await store.flush();
    expect(store.courses,isEmpty);expect(store.tasks,isEmpty);
    expect(store.archivedTerms.single['tasks'],hasLength(oldCount));
    final restored=AppStore();await restored.initialize();expect(restored.archivedTerms,hasLength(1));expect(restored.semester,'Next');
    await restored.importJson(store.exportJson());expect(restored.archivedTerms,hasLength(1));
  });
  test('Reminder plan changes on completion and due-date extension', () async {
    final store=AppStore();await store.initialize();store.updateProfile(name:'A',departmentName:'B',semesterName:'C',notify:true);
    final task=AcademicTask(id:'r',courseId:store.courses.first.id,title:'Reminder',kind:'assignment',deadline:DateTime.now().add(const Duration(days:2)),reminderMinutes:15);
    store.upsertTask(task);final plan=ReminderService.plan(store);expect(plan.single['id'],'task:r');
    store.upsertTask(task.copyWith(deadline:task.deadline.add(const Duration(days:1))));expect(ReminderService.plan(store).single['at'],isNot(plan.single['at']));
    store.toggleTask(store.tasks.firstWhere((t)=>t.id=='r'));expect(ReminderService.plan(store),isEmpty);
  });
}
