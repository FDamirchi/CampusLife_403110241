import 'package:campuslife_403110241/data/app_store.dart';
import 'package:campuslife_403110241/models/entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Seeds four courses and all four task kinds', () async {
    final store = AppStore();
    await store.initialize();
    expect(store.courses, hasLength(4));
    expect(store.totalUnits, 12);
    expect(store.tasks.map((e) => e.kind).toSet(), containsAll(['assignment', 'project', 'exam', 'quiz']));
  });

  test('Mutations persist between app launches', () async {
    final first = AppStore();
    await first.initialize();
    final original = first.tasks.first;
    first.toggleTask(original);
    first.updateProfile(name: 'تست', departmentName: 'کامپیوتر', semesterName: '۱۴۰۵-۱', notify: true);
    await first.flush();

    final second = AppStore();
    await second.initialize();
    expect(second.tasks.firstWhere((t) => t.id == original.id).done, true);
    expect(second.studentName, 'تست');
    expect(second.notificationsEnabled, true);
  });

  test('Deleting a course cascades to its tasks but preserves other courses', () async {
    final store = AppStore();
    await store.initialize();
    final courseId = store.courses.first.id;
    final otherId = store.courses.last.id;
    store.upsertTask(AcademicTask(id: 'test-task', courseId: courseId,
      title: 'یک کوییز', kind: 'quiz', deadline: DateTime(2030)));
    store.removeCourse(courseId);
    await store.flush();
    expect(store.findCourse(courseId), isNull);
    expect(store.tasks.any((t) => t.courseId == courseId), false);
    expect(store.findCourse(otherId), isNotNull);
  });

  test('New identifiers stay unique, including rapid consecutive creates', () async {
    final store = AppStore();
    await store.initialize();
    final ids = List.generate(500, (_) => store.newId());
    expect(ids.toSet(), hasLength(500));
  });

  test('Detects timetable overlaps and ignores the same course when edited', () async {
    final store = AppStore();
    await store.initialize();
    final first = store.courses.first;
    expect(store.conflictingCourses(first), isEmpty);
    final proposed = Course(id: 'new', name: 'درس جدید', code: '123', instructor: '', room: '', units: 3,
      colorValue: 0xFF555555, meetings: [first.meetings.first]);
    expect(store.conflictingCourses(proposed), contains(first.name));
  });

  test('Editing a course retains every weekly meeting', () async {
    final store = AppStore();
    await store.initialize();
    final original = store.courses.first;
    expect(original.meetings.length, greaterThan(1));
    store.upsertCourse(original.copyWith(name: 'نام ویرایش‌شده'));
    await store.flush();
    final reloaded = AppStore();
    await reloaded.initialize();
    expect(reloaded.findCourse(original.id)!.meetings, hasLength(original.meetings.length));
    expect(reloaded.findCourse(original.id)!.name, 'نام ویرایش‌شده');
  });

  test('Backup export can be restored after resetting sample data', () async {
    final store = AppStore();
    await store.initialize();
    store.upsertEvent(CampusEvent(id: 'custom', title: 'رویداد تست', date: DateTime(2030, 1, 2),
      start: 600, end: 660, location: '', kind: 'personal'));
    final backup = store.exportJson();
    store.resetExamples();
    expect(store.events.any((event) => event.id == 'custom'), false);
    await store.importJson(backup);
    expect(store.events.any((event) => event.id == 'custom'), true);
  });

  test('Invalid backup is rejected without destroying current data', () async {
    final store = AppStore();
    await store.initialize();
    final original = store.exportJson();
    await expectLater(store.importJson('{"courses":[], "tasks": [{"id":"bad"}], "events":[]}'), throwsFormatException);
    expect(store.exportJson(), original);
    await expectLater(store.importJson('not json'), throwsFormatException);
    expect(store.exportJson(), original);
  });

  test('Tasks cannot be attached to missing courses', () async {
    final store = AppStore();
    await store.initialize();
    expect(() => store.upsertTask(AcademicTask(id: 'x', courseId: '404', title: 'missing',
      kind: 'quiz', deadline: DateTime(2030))), throwsArgumentError);
  });
}
