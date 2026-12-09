import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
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
  @override Widget build(BuildContext context) {
    final filtered = widget.store.courses.where((c) => '${c.name} ${c.code} ${c.instructor}'.toLowerCase().contains(search.toLowerCase())).toList();
    return SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 24, 20, 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('کلاس‌های من', style: Theme.of(context).textTheme.headlineMedium),
            Text('${widget.store.courses.length} درس فعال • ${widget.store.semester}', style: Theme.of(context).textTheme.bodySmall),
          ])),
          IconButton.filled(onPressed: () => showCourseEditor(context, widget.store), icon: const Icon(Icons.add), tooltip: 'درس جدید'),
        ]),
        const SizedBox(height: 20),
        TextField(onChanged: (v) => setState(() => search = v), decoration: const InputDecoration(hintText: 'جستجوی درس یا استاد', prefixIcon: Icon(Icons.search))),
      ])),
      Expanded(child: filtered.isEmpty ? const EmptyState(title: 'درسی پیدا نشد', icon: Icons.menu_book_outlined) : ListView.separated(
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
                Text('کد ${course.code} • ${course.units} واحد', style: Theme.of(context).textTheme.bodySmall),
              ])),
              const Icon(Icons.chevron_left, color: AppColors.muted),
            ]),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.person_outline, size: 17, color: AppColors.muted), const SizedBox(width: 4), Expanded(child: Text(course.instructor, style: Theme.of(context).textTheme.bodySmall)),
              const Icon(Icons.assignment_outlined, size: 17, color: AppColors.muted), const SizedBox(width: 4), Text('$count فعالیت', style: Theme.of(context).textTheme.bodySmall),
            ]),
          ]));
        },
      )),
    ]));
  }
}
