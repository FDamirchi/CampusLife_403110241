import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';
import 'course_detail_page.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({required this.store, super.key});
  final AppStore store;
  @override State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  String search = '';
  int? selectedDay;
  bool projectsOnly = false;
  @override Widget build(BuildContext context) {
    final filtered = widget.store.courses.where((c) => '${c.name} ${c.code} ${c.instructor}'.toLowerCase().contains(search.toLowerCase()) && (selectedDay == null || c.meetings.any((m)=>m.day==selectedDay)) && (!projectsOnly || widget.store.tasksForCourse(c.id).any((t)=>t.kind=='project'))).toList();
    return SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('دروس تحصیلی', "Courses"), style: Theme.of(context).textTheme.headlineMedium),
            Text(tr('${widget.store.courses.length} درس فعال • ${widget.store.totalUnits} واحد', "${widget.store.courses.length} active courses • ${widget.store.totalUnits} credits"), style: Theme.of(context).textTheme.bodySmall),
          ])),
          IconButton.filled(onPressed: () => showCourseEditor(context, widget.store), icon: const Icon(Icons.add), tooltip: tr('درس جدید', "New course")),
        ]),
        const SizedBox(height: 20),
        TextField(onChanged: (v) => setState(() => search = v), decoration: InputDecoration(hintText: tr('جستجوی نام درس، کد یا استاد', "Search by course, code or instructor"), prefixIcon: const Icon(Icons.search))),
        const SizedBox(height: 8),
        SizedBox(height: 46, child: ListView(scrollDirection: Axis.horizontal, children: [
          Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(tr('همه', "All")), selected: selectedDay == null && !projectsOnly, onSelected: (_) => setState(() { selectedDay = null; projectsOnly = false; }))),
          Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: FilterChip(label: Text(tr('دارای پروژه', "With project")), selected: projectsOnly, onSelected: (v) => setState(() => projectsOnly = v))),
          for (int i=0; i<7; i++) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: ChoiceChip(label: Text(dayNames[(i+widget.store.weekStart)%7]), selected: selectedDay == (i+widget.store.weekStart)%7, onSelected: (v) => setState(() => selectedDay = v ? (i+widget.store.weekStart)%7 : null))),
        ])),
      ])),
      Expanded(child: filtered.isEmpty ? EmptyState(title: tr('درسی پیدا نشد', "No courses found"), icon: Icons.menu_book_outlined) : ListView.separated(
        itemCount: filtered.length, padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final course = filtered[i];
          final count = widget.store.tasksForCourse(course.id).where((t) => !t.done).length;
          return ContentCard(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: widget.store, courseId: course.id))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: course.color.withValues(alpha: .14), borderRadius: BorderRadius.circular(15)), child: Icon(Icons.menu_book_rounded, color: course.color)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(course.name, style: Theme.of(context).textTheme.titleMedium),
                Text(tr('کد ${course.code} • ${course.units} واحد', "Code ${course.code} • ${course.units} credits"), style: Theme.of(context).textTheme.bodySmall),
              ])),
              const Icon(Icons.chevron_left, color: AppColors.muted),
            ]),
            const SizedBox(height: 14),
            if (course.meetings.isNotEmpty) Text(course.meetings.map((m) => '${dayNames[m.day]} ${clockTime(m.start)}').join(' • '), style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.person_outline, size: 17, color: AppColors.muted), const SizedBox(width: 4), Expanded(child: Text(course.instructor, style: Theme.of(context).textTheme.bodySmall)),
              const Icon(Icons.assignment_outlined, size: 17, color: AppColors.muted), const SizedBox(width: 4), Text(tr('$count فعالیت', "$count activities"), style: Theme.of(context).textTheme.bodySmall),
            ]),
          ]));
        },
      )),
    ]));
  }
}
