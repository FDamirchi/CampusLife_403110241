import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/persian_dates.dart';

class ClassMeeting {
  const ClassMeeting({required this.day, required this.start, required this.end});
  final int day; // Saturday = 0, ... Friday = 6
  final int start; // minutes since midnight
  final int end;

  Map<String, dynamic> toJson() => {'day': day, 'start': start, 'end': end};
  factory ClassMeeting.fromJson(Map<String, dynamic> json) => ClassMeeting(
        day: json['day'] as int,
        start: json['start'] as int,
        end: json['end'] as int,
      );
}

class Course {
  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.room,
    required this.units,
    required this.colorValue,
    required this.meetings,
    this.grade,
  });
  final String id;
  final String name;
  final String code;
  final String instructor;
  final String room;
  final int units;
  final int colorValue;
  final List<ClassMeeting> meetings;
  final double? grade;
  Color get color => Color(colorValue);

  Course copyWith({String? name, String? code, String? instructor, String? room, int? units, int? colorValue, List<ClassMeeting>? meetings, double? grade}) => Course(
    id: id, name: name ?? this.name, code: code ?? this.code,
    instructor: instructor ?? this.instructor, room: room ?? this.room,
    units: units ?? this.units, colorValue: colorValue ?? this.colorValue,
    meetings: meetings ?? this.meetings, grade: grade ?? this.grade,
  );
  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'code': code, 'instructor': instructor,
    'room': room, 'units': units, 'colorValue': colorValue,
    'meetings': meetings.map((e) => e.toJson()).toList(), 'grade': grade,
  };
  factory Course.fromJson(Map<String, dynamic> j) => Course(
    id: j['id'] as String, name: j['name'] as String,
    code: j['code'] as String, instructor: j['instructor'] as String,
    room: j['room'] as String, units: j['units'] as int,
    colorValue: j['colorValue'] as int, grade: (j['grade'] as num?)?.toDouble(),
    meetings: (j['meetings'] as List).map((e) => ClassMeeting.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
  );
}

class ChecklistItem {
  const ChecklistItem(this.title, {this.done = false});
  final String title;
  final bool done;
  Map<String, dynamic> toJson() => {'title': title, 'done': done};
  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(j['title'] as String, done: j['done'] as bool? ?? false);
}
class ProjectPhase {
  const ProjectPhase({required this.id, required this.title, required this.deadline, this.details = '', this.items = const [], this.done = false});
  final String id, title, details;
  final DateTime deadline;
  final List<ChecklistItem> items;
  final bool done;
  ProjectPhase copyWith({List<ChecklistItem>? items, bool? done}) => ProjectPhase(id: id, title: title, deadline: deadline, details: details, items: items ?? this.items, done: done ?? this.done);
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'deadline': deadline.toIso8601String(), 'details': details, 'items': items.map((x) => x.toJson()).toList(), 'done': done};
  factory ProjectPhase.fromJson(Map<String, dynamic> j) => ProjectPhase(id: j['id'] as String, title: j['title'] as String, deadline: DateTime.parse(j['deadline'] as String), details: j['details'] as String? ?? '', items: decodeItems(j['items']), done: j['done'] as bool? ?? false);
}
List<ChecklistItem> decodeItems(dynamic raw) => ((raw as List?) ?? []).map((x) => ChecklistItem.fromJson(Map<String, dynamic>.from(x as Map))).toList();
class DeadlineExtension {
  const DeadlineExtension(this.date, this.reason);
  final DateTime date;
  final String reason;
  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'reason': reason};
  factory DeadlineExtension.fromJson(Map<String, dynamic> j) => DeadlineExtension(DateTime.parse(j['date'] as String), j['reason'] as String? ?? '');
}
class AcademicTask {
  const AcademicTask({required this.id, required this.courseId, required this.title, required this.kind, required this.deadline, this.details = '', this.done = false, this.originalDeadline, this.extensions = const [], this.items = const [], this.phases = const [], this.examType = 'midterm', this.location = '', this.seat = '', this.topics = '', this.prep = 0, this.reminderMinutes = -1, this.createdAt});
  final String id, courseId, title, kind, details, examType, location, seat, topics;
  final DateTime deadline;
  final DateTime? originalDeadline, createdAt;
  final bool done;
  final int prep, reminderMinutes;
  final List<DeadlineExtension> extensions;
  final List<ChecklistItem> items;
  final List<ProjectPhase> phases;
  DateTime get initialDeadline => originalDeadline ?? deadline;
  double get progress => done ? 1 : kind == 'project' && phases.isNotEmpty ? phases.where((p) => p.done).length / phases.length : kind == 'assignment' && items.isNotEmpty ? items.where((i) => i.done).length / items.length : (kind == 'exam' || kind == 'quiz') ? prep / 100 : 0;
  String get status {
    if (done) return tr('تکمیل‌شده', "Completed");
    final due = createdAt == null && deadline.hour == 0 && deadline.minute == 0 ? DateTime(deadline.year, deadline.month, deadline.day, 23, 59, 59) : deadline;
    if (DateTime.now().isAfter(due)) return tr('دیرکرده', "Overdue");
    if (extensions.isNotEmpty) return tr('دارای تمدید', "Extended");
    return progress > 0 ? tr('در حال انجام', "In progress") : tr('شروع‌نشده', "Not started");
  }
  AcademicTask copyWith({String? title, String? kind, DateTime? deadline, String? details, bool? done, DateTime? originalDeadline, List<DeadlineExtension>? extensions, List<ChecklistItem>? items, List<ProjectPhase>? phases, String? examType, String? location, String? seat, String? topics, int? prep, int? reminderMinutes}) => AcademicTask(
    id: id, courseId: courseId, title: title ?? this.title, kind: kind ?? this.kind,
    deadline: deadline ?? this.deadline, details: details ?? this.details, done: done ?? this.done, originalDeadline: originalDeadline ?? this.originalDeadline, createdAt: createdAt,
    extensions: extensions ?? this.extensions, items: items ?? this.items, phases: phases ?? this.phases,
    examType: examType ?? this.examType, location: location ?? this.location, seat: seat ?? this.seat, topics: topics ?? this.topics, prep: prep ?? this.prep, reminderMinutes: reminderMinutes ?? this.reminderMinutes,
  );
  Map<String, dynamic> toJson() => {
    'id': id, 'courseId': courseId, 'title': title, 'kind': kind,
    'deadline': deadline.toIso8601String(), 'details': details, 'done': done, 'originalDeadline': originalDeadline?.toIso8601String(), 'createdAt': createdAt?.toIso8601String(),
    'extensions': extensions.map((x) => x.toJson()).toList(), 'items': items.map((x) => x.toJson()).toList(), 'phases': phases.map((x) => x.toJson()).toList(),
    'examType': examType, 'location': location, 'seat': seat, 'topics': topics, 'prep': prep, 'reminderMinutes': reminderMinutes,
  };
  factory AcademicTask.fromJson(Map<String, dynamic> j) => AcademicTask(
    id: j['id'] as String, courseId: j['courseId'] as String, title: j['title'] as String, kind: j['kind'] as String,
    deadline: DateTime.parse(j['deadline'] as String), details: j['details'] as String? ?? '', done: j['done'] as bool? ?? false,
    originalDeadline: j['originalDeadline'] == null ? null : DateTime.parse(j['originalDeadline'] as String), createdAt: DateTime.tryParse(j['createdAt'] as String? ?? ''),
    extensions: ((j['extensions'] as List?) ?? []).map((x) => DeadlineExtension.fromJson(Map<String, dynamic>.from(x as Map))).toList(),
    items: decodeItems(j['items']), phases: ((j['phases'] as List?) ?? []).map((x) => ProjectPhase.fromJson(Map<String, dynamic>.from(x as Map))).toList(),
    examType: j['examType'] as String? ?? 'midterm', location: j['location'] as String? ?? '', seat: j['seat'] as String? ?? '', topics: j['topics'] as String? ?? '', prep: (j['prep'] as int? ?? 0).clamp(0, 100).toInt(), reminderMinutes: j['reminderMinutes'] as int? ?? -1,
  );
}

class CampusEvent {
  const CampusEvent({required this.id, required this.title, required this.date, required this.start, required this.end, required this.location, required this.kind, this.notes = '', this.reminderMinutes = -1, this.organizer = '', this.poster = ''});
  final String id;
  final String title;
  final DateTime date;
  final int start;
  final int end;
  final String location;
  final String kind;
  final String notes, organizer, poster;
  final int reminderMinutes;
  CampusEvent copyWith({String? title, DateTime? date, int? start, int? end, String? location, String? kind, String? notes, int? reminderMinutes, String? organizer, String? poster}) => CampusEvent(
    id: id, title: title ?? this.title, date: date ?? this.date,
    start: start ?? this.start, end: end ?? this.end, location: location ?? this.location,
    kind: kind ?? this.kind, notes: notes ?? this.notes, reminderMinutes: reminderMinutes ?? this.reminderMinutes, organizer: organizer ?? this.organizer, poster: poster ?? this.poster,
  );
  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'date': date.toIso8601String(), 'start': start, 'end': end, 'location': location, 'kind': kind, 'notes': notes, 'reminderMinutes': reminderMinutes, 'organizer': organizer, 'poster': poster};
  factory CampusEvent.fromJson(Map<String, dynamic> j) => CampusEvent(
    id: j['id'] as String, title: j['title'] as String,
    date: DateTime.parse(j['date'] as String), start: j['start'] as int,
    end: j['end'] as int, location: j['location'] as String,
    kind: j['kind'] as String, notes: (j['notes'] ?? '') as String, reminderMinutes: j['reminderMinutes'] as int? ?? -1, organizer: j['organizer'] as String? ?? '', poster: j['poster'] as String? ?? '',
  );
}

List<String> get dayNames => [tr('شنبه', "Saturday"), tr('یکشنبه', "Sunday"), tr('دوشنبه', "Monday"), tr('سه‌شنبه', "Tuesday"), tr('چهارشنبه', "Wednesday"), tr('پنجشنبه', "Thursday"), tr('جمعه', "Friday")];
int weekdayIndex(DateTime d) => (d.weekday + 1) % 7;
String twoDigits(int number) => number.toString().padLeft(2, '0');
String clockTime(int minutes) => '${twoDigits(minutes ~/ 60)}:${twoDigits(minutes % 60)}';
String dateText(DateTime d) => AppLocale.english ? '${d.year}-${twoDigits(d.month)}-${twoDigits(d.day)}' : PersianDate.fromDate(d).toString();
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
String kindName(String kind) {
  switch (kind) {
    case 'assignment': return tr('تکلیف', "Assignment");
    case 'project': return tr('پروژه', "Project");
    case 'exam': return tr('امتحان', "Exam");
    case 'quiz': return tr('کوییز', "Quiz");
    default: return kind;
  }
}

Map<String,String> get eventKinds => {'personal':tr('شخصی', "Personal"), 'university':tr('دانشگاهی', "University"), 'academic':tr('آموزشی', "Academic"), 'workshop':tr('کارگاه', "Workshop"), 'seminar':tr('سمینار', "Seminar"), 'cultural':tr('فرهنگی', "Cultural"), 'sports':tr('ورزشی', "Sports"), 'other':tr('سایر', "Other")};
