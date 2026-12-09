import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/entities.dart';
import '../core/locale.dart';

/// Single source of truth for the offline app.
/// All mutations notify the UI immediately and are persisted in write order.
class AppStore extends ChangeNotifier {
  static const cacheKey = 'campuslife.403110241.v1';
  SharedPreferences? _preferences;
  Future<void> _writeQueue = Future<void>.value();
  int _idSequence = 0;

  List<Course> courses = [];
  List<AcademicTask> tasks = [];
  List<CampusEvent> events = [];
  String studentName = 'دانشجوی شریف';
  String department = 'مهندسی کامپیوتر';
  String semester = 'نیمسال جاری';
  bool notificationsEnabled = false;
  bool darkMode = false;
  bool followSystemTheme = false;
  String language = 'fa';
  int weekStart = 0; // Saturday, using the existing meeting-day indexing.
  bool onboardingDone = false;
  String studentId = '403110241';
  String profileImage = '';
  int defaultReminder = 60;
  DateTime? termStart, termEnd;
  List<Map<String, dynamic>> archivedTerms = [];
  String faculty = '';

  void updateSettings({bool? dark, int? reminder, String? facultyName, bool? systemTheme, String? locale, int? firstDay, bool? setupDone, String? studentNumber, String? image}) {
    if (dark != null) { darkMode = dark; followSystemTheme = false; }
    followSystemTheme = systemTheme ?? followSystemTheme;
    if (locale != null && locale != language) {
      language = locale == 'en' ? 'en' : 'fa';
      weekStart = language == 'en' ? 2 : 0;
    }
    if (firstDay != null) { weekStart = firstDay.clamp(0, 6).toInt(); }
    onboardingDone = setupDone ?? onboardingDone;
    studentId = studentNumber ?? studentId;
    profileImage = image ?? profileImage;
    defaultReminder = reminder ?? defaultReminder;
    faculty = facultyName ?? faculty;
    _save();
  }
  void updateTermDates(DateTime start, DateTime end) {
    if (end.isBefore(start)) throw ArgumentError('Invalid term dates');
    termStart = start; termEnd = end; _save();
  }
  void archiveAndStart(String name, DateTime start, DateTime end) {
    if(name.trim().isEmpty || end.isBefore(start)) throw ArgumentError('Invalid semester');
    archivedTerms = [...archivedTerms, {'name':semester, 'gpa':gpa, 'start':termStart?.toIso8601String(), 'end':termEnd?.toIso8601String(), 'courses':courses.map((c)=>c.toJson()).toList(), 'tasks':tasks.map((t)=>t.toJson()).toList(), 'archivedAt':DateTime.now().toIso8601String()}];
    semester=name.trim(); termStart=start; termEnd=end; courses=[]; tasks=[]; _save();
  }


  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    final saved = _preferences!.getString(cacheKey);
    if (saved != null) {
      try {
        _loadJson(saved);
        notifyListeners();
        return;
      } on FormatException {
        // A malformed cache must not prevent the app from opening.
      } on TypeError {
        // Older/incompatible cache values are replaced with demo content.
      }
    }
    _seedExamples();
    _save();
    await flush();
  }

  /// Useful for demos and for explicit backup/restoration.
  String exportJson() => const JsonEncoder.withIndent('  ').convert(_snapshot());

  Future<void> importJson(String input) async {
    // Validate everything before modifying the store; failed imports are atomic.
    final parsed = _parseJson(input);
    courses = parsed.courses;
    tasks = parsed.tasks;
    events = parsed.events;
    studentName = parsed.name;
    department = parsed.department;
    semester = parsed.semester;
    notificationsEnabled = parsed.notifications;
    darkMode = parsed.darkMode; followSystemTheme = parsed.followSystemTheme; language = parsed.language; weekStart = parsed.weekStart; onboardingDone = parsed.onboardingDone; studentId = parsed.studentId; profileImage = parsed.profileImage; defaultReminder = parsed.defaultReminder; faculty = parsed.faculty;
    termStart = parsed.termStart; termEnd = parsed.termEnd; archivedTerms = parsed.archivedTerms;
    _save();
    await flush();
  }

  void _loadJson(String json) {
    final parsed = _parseJson(json);
    courses = parsed.courses;
    tasks = parsed.tasks;
    events = parsed.events;
    studentName = parsed.name;
    department = parsed.department;
    semester = parsed.semester;
    notificationsEnabled = parsed.notifications;
    darkMode = parsed.darkMode; followSystemTheme = parsed.followSystemTheme; language = parsed.language; weekStart = parsed.weekStart; onboardingDone = parsed.onboardingDone; studentId = parsed.studentId; profileImage = parsed.profileImage; defaultReminder = parsed.defaultReminder; faculty = parsed.faculty;
    termStart = parsed.termStart; termEnd = parsed.termEnd; archivedTerms = parsed.archivedTerms;
  }

  _ParsedBackup _parseJson(String json) {
    try {
      final data = jsonDecode(json);
      if (data is! Map<String, dynamic>) throw FormatException(tr('ساختار فایل پشتیبان نامعتبر است.', 'Invalid backup structure.'));
      final coursesRaw = data['courses'];
      final tasksRaw = data['tasks'];
      final eventsRaw = data['events'];
      if (coursesRaw is! List || tasksRaw is! List || eventsRaw is! List) {
        throw FormatException(tr('فهرست درس‌ها، فعالیت‌ها یا رویدادها وجود ندارد.', 'Missing courses, activities or events.'));
      }
      final c = coursesRaw.map((e) => Course.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      final t = tasksRaw.map((e) => AcademicTask.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      final v = eventsRaw.map((e) => CampusEvent.fromJson(Map<String, dynamic>.from(e as Map))).toList();
      final ids = c.map((e) => e.id).toSet();
      if (ids.length != c.length || t.map((e) => e.id).toSet().length != t.length ||
          v.map((e) => e.id).toSet().length != v.length) {
        throw FormatException(tr('شناسه تکراری در داده‌ها وجود دارد.', 'Duplicate IDs in data.'));
      }
      if (t.any((e) => !ids.contains(e.courseId))) {
        throw FormatException(tr('یک فعالیت به درس ناموجود اشاره می‌کند.', 'An activity references a missing course.'));
      }
      for (final course in c) {
        if (course.name.trim().isEmpty || course.units < 1 || course.units > 6 || (course.grade != null && (!course.grade!.isFinite || course.grade! < 0 || course.grade! > 20)) ||
            course.meetings.any((m) => m.day < 0 || m.day > 6 || m.start < 0 || m.end > 1440 || m.start >= m.end)) {
          throw FormatException(tr('اطلاعات یک درس نامعتبر است.', 'Invalid course data.'));
        }
      }
      if (v.any((e) => e.start < 0 || e.end > 1440 || e.start >= e.end)) {
        throw FormatException(tr('ساعت یک رویداد نامعتبر است.', 'Invalid event time.'));
      }
      final archives = ((data['archivedTerms'] as List?) ?? []).map((e) => Map<String,dynamic>.from(e as Map)).toList();
      for(final archive in archives) {
        if (archive['name'] is! String) throw FormatException(tr('ترم آرشیوشده نامعتبر است.', 'Invalid archived semester.'));
        _parseJson(jsonEncode({'courses':archive['courses'],'tasks':archive['tasks'],'events':[]}));
      }
      return _ParsedBackup(
        courses: c, tasks: t, events: v,
        name: (data['studentName'] as String?) ?? studentName,
        department: (data['department'] as String?) ?? department,
        semester: (data['semester'] as String?) ?? semester,
        notifications: (data['notificationsEnabled'] as bool?) ?? false,
        darkMode: data['darkMode'] as bool? ?? false, followSystemTheme: data['followSystemTheme'] as bool? ?? false, language: data['language'] == 'en' ? 'en' : 'fa', weekStart: (data['weekStart'] as int? ?? (data['language'] == 'en' ? 2 : 0)).clamp(0,6).toInt(), onboardingDone: data['onboardingDone'] as bool? ?? true, studentId: data['studentId'] as String? ?? '403110241', profileImage: data['profileImage'] as String? ?? '', defaultReminder: (data['defaultReminder'] as int? ?? 60).clamp(1,10080).toInt(), faculty: data['faculty'] as String? ?? '',
        termStart: DateTime.tryParse(data['termStart'] as String? ?? ''), termEnd: DateTime.tryParse(data['termEnd'] as String? ?? ''), archivedTerms: archives,
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      throw FormatException(tr('فایل پشتیبان معتبر نیست یا نسخه آن پشتیبانی نمی‌شود.', 'Invalid or unsupported backup.'));
    }
  }

  Map<String, dynamic> _snapshot() => {
    'schemaVersion': 2,
    'followSystemTheme': followSystemTheme, 'language': language, 'weekStart': weekStart, 'onboardingDone': onboardingDone, 'profileImage': profileImage,
    'darkMode': darkMode, 'defaultReminder': defaultReminder, 'faculty': faculty, 'termStart': termStart?.toIso8601String(), 'termEnd': termEnd?.toIso8601String(), 'archivedTerms': archivedTerms,
    'studentId': studentId,
    'courses': courses.map((e) => e.toJson()).toList(),
    'tasks': tasks.map((e) => e.toJson()).toList(),
    'events': events.map((e) => e.toJson()).toList(),
    'studentName': studentName,
    'department': department,
    'semester': semester,
    'notificationsEnabled': notificationsEnabled,
  };

  void _save() {
    final encoded = jsonEncode(_snapshot());
    notifyListeners();
    _writeQueue = _writeQueue.then((_) async {
      await _preferences?.setString(cacheKey, encoded);
    });
  }

  /// Await in tests and before closing an app after an important import.
  Future<void> flush() => _writeQueue;

  String newId() => '${DateTime.now().microsecondsSinceEpoch}_${_idSequence++}';

  Course? findCourse(String id) {
    for (final item in courses) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<AcademicTask> tasksForCourse(String id) => tasks.where((t) => t.courseId == id).toList()
    ..sort((a, b) => a.deadline.compareTo(b.deadline));

  List<AcademicTask> get upcomingTasks => tasks.where((t) => !t.done).toList()
    ..sort((a, b) => a.deadline.compareTo(b.deadline));

  int get totalUnits => courses.fold(0, (sum, course) => sum + course.units);
  double? get gpa { final graded=courses.where((c)=>c.grade!=null).toList(); final credits=graded.fold<int>(0,(sum,c)=>sum+c.units); return credits==0?null:graded.fold<double>(0,(sum,c)=>sum+c.grade!*c.units)/credits; }
  int get completedCount => tasks.where((t) => t.done).length;

  /// Returns meetings that conflict with a proposed course, including all its weekly slots.
  List<String> conflictingCourses(Course proposed) {
    final names = <String>{};
    for (final other in courses) {
      if (other.id == proposed.id) continue;
      for (final a in proposed.meetings) {
        for (final b in other.meetings) {
          if (a.day == b.day && a.start < b.end && b.start < a.end) names.add(other.name);
        }
      }
    }
    return names.toList();
  }

  void upsertCourse(Course course) {
    courses = [...courses.where((c) => c.id != course.id), course];
    _save();
  }

  void removeCourse(String id) {
    courses = courses.where((c) => c.id != id).toList();
    tasks = tasks.where((t) => t.courseId != id).toList();
    _save();
  }

  void upsertTask(AcademicTask task) {
    if (findCourse(task.courseId) == null) throw ArgumentError.value(task.courseId, 'courseId');
    tasks = [...tasks.where((t) => t.id != task.id), task];
    _save();
  }

  void removeTask(String id) {
    tasks = tasks.where((t) => t.id != id).toList();
    _save();
  }

  void toggleTask(AcademicTask task) => upsertTask(task.copyWith(done: !task.done));

  void upsertEvent(CampusEvent event) {
    events = [...events.where((e) => e.id != event.id), event];
    _save();
  }

  void removeEvent(String id) {
    events = events.where((e) => e.id != id).toList();
    _save();
  }

  double? get cumulativeGpa {
    final all = [...courses, for (final term in archivedTerms) for (final c in (term['courses'] as List)) Course.fromJson(Map<String,dynamic>.from(c as Map))];
    final graded = all.where((c) => c.grade != null);
    final credits = graded.fold<int>(0, (n,c) => n + c.units);
    return credits == 0 ? null : graded.fold<double>(0, (n,c) => n + c.grade! * c.units) / credits;
  }

  void updateProfile({required String name, required String departmentName, required String semesterName, required bool notify}) {
    studentName = name.trim();
    department = departmentName.trim();
    semester = semesterName.trim();
    notificationsEnabled = notify;
    _save();
  }

  void resetExamples() {
    _seedExamples();
    _save();
  }

  void _seedExamples() {
    archivedTerms = []; termStart = null; termEnd = null; defaultReminder = 60; faculty = ''; profileImage = ''; studentId = '403110241'; 
    studentName = 'دانشجوی شریف';
    department = 'مهندسی کامپیوتر';
    semester = 'نیمسال جاری';
    notificationsEnabled = false;
    courses = [
      const Course(id: 'c1', name: 'برنامه‌سازی موبایل', code: '40417', instructor: 'دکتر رضایی', room: 'دانشکده کامپیوتر، ۱۰۱', units: 3, colorValue: 0xFF2563EB,
          meetings: [ClassMeeting(day: 0, start: 540, end: 630), ClassMeeting(day: 2, start: 540, end: 630)]),
      const Course(id: 'c2', name: 'پایگاه داده', code: '40343', instructor: 'دکتر محمدی', room: 'سالن ۲۰۴', units: 3, colorValue: 0xFF10A48A,
          meetings: [ClassMeeting(day: 1, start: 660, end: 750), ClassMeeting(day: 3, start: 660, end: 750)]),
      const Course(id: 'c3', name: 'هوش مصنوعی', code: '40324', instructor: 'دکتر احمدی', room: 'سالن ۱۰۳', units: 3, colorValue: 0xFFFF9860,
          meetings: [ClassMeeting(day: 0, start: 840, end: 930), ClassMeeting(day: 2, start: 840, end: 930)]),
      const Course(id: 'c4', name: 'مهندسی نرم‌افزار', code: '40452', instructor: 'دکتر کریمی', room: 'آزمایشگاه ۳', units: 3, colorValue: 0xFF3E8AD8,
          meetings: [ClassMeeting(day: 4, start: 540, end: 720)]),
    ];
    final now = dateOnly(DateTime.now());
    tasks = [
      AcademicTask(id: 't1', courseId: 'c1', title: 'پیاده‌سازی رابط CampusLife', kind: 'project', deadline: now.add(const Duration(days: 4)), details: 'طراحی صفحات و تعاملات اصلی'),
      AcademicTask(id: 't2', courseId: 'c2', title: 'تمرین کوئری‌های SQL', kind: 'assignment', deadline: now.add(const Duration(days: 2))),
      AcademicTask(id: 't3', courseId: 'c3', title: 'کوییز فصل جستجو', kind: 'quiz', deadline: now.add(const Duration(days: 6))),
      AcademicTask(id: 't4', courseId: 'c4', title: 'تحویل نمودار UML', kind: 'assignment', deadline: now.add(const Duration(days: 9))),
      AcademicTask(id: 't5', courseId: 'c3', title: 'آزمون میان‌ترم', kind: 'exam', deadline: now.add(const Duration(days: 12))),
    ];
    events = [
      CampusEvent(id: 'e1', title: 'جلسه گروه پروژه', date: now.add(const Duration(days: 1)), start: 780, end: 840, location: 'کتابخانه مرکزی', kind: 'university'),
      CampusEvent(id: 'e2', title: 'کارگاه برنامه‌نویسی', date: now.add(const Duration(days: 5)), start: 900, end: 1020, location: 'سالن همایش', kind: 'university'),
    ];
  }
}

class _ParsedBackup {
  const _ParsedBackup({required this.courses, required this.tasks, required this.events, required this.name, required this.department, required this.semester, required this.notifications, required this.darkMode, required this.followSystemTheme, required this.language, required this.weekStart, required this.onboardingDone, required this.studentId, required this.profileImage, required this.defaultReminder, required this.faculty, required this.termStart, required this.termEnd, required this.archivedTerms});
  final List<Course> courses;
  final List<AcademicTask> tasks;
  final List<CampusEvent> events;
  final String name;
  final String department;
  final String semester;
  final bool notifications, darkMode, followSystemTheme, onboardingDone;
  final String language, studentId, profileImage;
  final int weekStart;
  final int defaultReminder;
  final String faculty;
  final DateTime? termStart, termEnd;
  final List<Map<String,dynamic>> archivedTerms;
}
