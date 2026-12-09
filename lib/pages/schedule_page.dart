import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';
import 'course_detail_page.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({required this.store, super.key});
  final AppStore store;
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int day = weekdayIndex(DateTime.now());
  bool showWeek = false;

  void openCourse(String id) => Navigator.push(context,
    MaterialPageRoute(builder: (_) => CourseDetailPage(store: widget.store, courseId: id)));

  @override
  Widget build(BuildContext context) {
    final meetings = <({Course course, ClassMeeting meeting})>[
      for (final c in widget.store.courses)
        for (final m in c.meetings)
          if (m.day == day) (course: c, meeting: m),
    ]..sort((a, b) => a.meeting.start.compareTo(b.meeting.start));
    return SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 8), child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('جدول زمانی', style: Theme.of(context).textTheme.headlineMedium),
          const Text('برنامه هفتگی کلاس‌های شما', style: TextStyle(color: AppColors.muted)),
        ])),
        IconButton.filledTonal(tooltip: 'افزودن درس', onPressed: () => showCourseEditor(context, widget.store), icon: const Icon(Icons.add)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), child: Row(children: [
        Expanded(child: Text('${widget.store.courses.length} درس • ${widget.store.totalUnits} واحد', style: Theme.of(context).textTheme.bodySmall)),
        SegmentedButton<bool>(segments: const [
          ButtonSegment(value: false, label: Text('روزانه'), icon: Icon(Icons.view_agenda_outlined)),
          ButtonSegment(value: true, label: Text('هفتگی'), icon: Icon(Icons.grid_view_outlined)),
        ], selected: {showWeek}, onSelectionChanged: (choice) => setState(() => showWeek = choice.first)),
      ])),
      if (!showWeek) ...[
        SizedBox(height: 64, child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
          itemCount: 7,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => ChoiceChip(
            label: Text(dayNames[i]), selected: day == i,
            selectedColor: AppColors.indigo.withValues(alpha: 0.15),
            onSelected: (_) => setState(() => day = i),
          ),
        )),
        Expanded(child: meetings.isEmpty
          ? const EmptyState(title: 'کلاسی در این روز ثبت نشده', icon: Icons.event_busy,
              subtitle: 'با افزودن درس، برنامه این روز تکمیل می‌شود.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              itemCount: meetings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final entry = meetings[i];
                return ContentCard(onTap: () => openCourse(entry.course.id), child: Row(children: [
                  Column(children: [
                    Text(clockTime(entry.meeting.start), style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Icon(Icons.more_vert, size: 16, color: AppColors.muted),
                    const SizedBox(height: 8),
                    Text(clockTime(entry.meeting.end), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ]),
                  const SizedBox(width: 14),
                  Container(width: 5, height: 85, decoration: BoxDecoration(color: entry.course.color, borderRadius: BorderRadius.circular(8))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(entry.course.name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(entry.course.instructor, style: Theme.of(context).textTheme.bodySmall),
                    Text(entry.course.room, style: Theme.of(context).textTheme.bodySmall),
                  ])),
                  const Icon(Icons.chevron_left, color: AppColors.muted),
                ]));
              },
            )),
      ] else Expanded(child: _WeekGrid(courses: widget.store.courses, onCourseTap: openCourse)),
    ]));
  }
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.courses, required this.onCourseTap});
  final List<Course> courses;
  final ValueChanged<String> onCourseTap;
  static const double hourHeight = 64;
  static const double dayWidth = 126;
  static const int startHour = 7;
  static const int endHour = 22;

  @override
  Widget build(BuildContext context) => Scrollbar(
    thumbVisibility: false,
    child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(
      width: 58 + 7 * dayWidth,
      child: ListView(children: [
        Row(children: [
          const SizedBox(width: 58),
          for (int i = 0; i < 7; i++)
            SizedBox(width: dayWidth, height: 46, child: Center(child: Text(dayNames[i],
              style: TextStyle(color: i == weekdayIndex(DateTime.now()) ? AppColors.indigo : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700, fontSize: 12)))),
        ]),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 58, height: (endHour - startHour) * hourHeight,
            child: Stack(children: [
              for (int hour = startHour; hour < endHour; hour++)
                Positioned(top: (hour - startHour) * hourHeight, right: 3, child: Text('${twoDigits(hour)}:00',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted))),
            ])),
          for (int day = 0; day < 7; day++)
            SizedBox(width: dayWidth, height: (endHour - startHour) * hourHeight,
              child: Stack(children: [
                for (int h = 0; h < endHour - startHour; h++)
                  Positioned(top: h * hourHeight, right: 0, left: 0,
                    child: const Divider(height: 1, color: AppColors.border)),
                for (final course in courses)
                  for (final meeting in course.meetings)
                    if (meeting.day == day && meeting.end > startHour * 60 && meeting.start < endHour * 60)
                      Positioned(
                        top: ((meeting.start.clamp(startHour * 60, endHour * 60) - startHour * 60) / 60) * hourHeight,
                        height: (((meeting.end.clamp(startHour * 60, endHour * 60) -
                            meeting.start.clamp(startHour * 60, endHour * 60)) / 60) * hourHeight).clamp(22.0, 1000.0).toDouble(),
                        right: 3, left: 3,
                        child: Material(color: course.color.withValues(alpha: .15), borderRadius: BorderRadius.circular(9),
                          child: InkWell(onTap: () => onCourseTap(course.id), borderRadius: BorderRadius.circular(9),
                            child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(
                              border: Border(right: BorderSide(color: course.color, width: 3))),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(course.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.w800, color: course.color, fontSize: 11)),
                                Text(clockTime(meeting.start), style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface)),
                              ]),
                            )),
                          ),
                        ),
              ])),
        ]),
      ]),
    )),
  );
}
