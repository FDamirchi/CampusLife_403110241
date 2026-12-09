import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';
import 'course_detail_page.dart';
import 'events_page.dart';
import 'search_page.dart';
import 'reminders_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.store, required this.goToTab, super.key});
  final AppStore store;
  final ValueChanged<int> goToTab;

  @override Widget build(BuildContext context) {
    final today = DateTime.now();
    final meetings = <({Course course, ClassMeeting meeting})>[
      for (final c in store.courses)
        for (final m in c.meetings)
          if (m.day == weekdayIndex(today)) (course: c, meeting: m),
    ]..sort((a, b) => a.meeting.start.compareTo(b.meeting.start));
    final pending = store.upcomingTasks;
    final soon = (store.events.where((e) => !dateOnly(e.date).isBefore(dateOnly(today))).toList()..sort((a,b) => a.date.compareTo(b.date)));
    final activeAssignments = store.tasks.where((t) => t.kind == 'assignment' && !t.done).length;
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('CampusLife', style: TextStyle(color: AppColors.indigo, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(tr('سلام، ${store.studentName}', "Hello, ${store.studentName}"), style: Theme.of(context).textTheme.headlineMedium),
          Text('${dayNames[weekdayIndex(today)]} | ${dateText(today)} • ${store.semester}', style: Theme.of(context).textTheme.bodySmall),
        ])),
        IconButton(tooltip:tr('جستجو', "Search"),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>GlobalSearchPage(store:store))),icon:const Icon(Icons.search)),
        IconButton(tooltip:tr('یادآوری‌ها', "Reminders"),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RemindersPage(store:store))),icon:const Icon(Icons.notifications_outlined)),
      ]),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.indigo, borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('برنامه تحصیلی شما', "Your academic overview"), style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        Text(tr('${store.courses.length} درس در ${store.semester}', "${store.courses.length} courses in ${store.semester}"), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        Row(children: [
          _SummaryMetric(label: tr('معدل کل', "Cumulative GPA"), value: store.cumulativeGpa?.toStringAsFixed(2) ?? '—'),
          const SizedBox(width: 12),
          _SummaryMetric(label: tr('واحدهای جاری', "Current credits"), value: '${store.totalUnits}'),
          const SizedBox(width: 12),
          _SummaryMetric(label: tr('تمرین‌های فعال', "Active assignments"), value: '$activeAssignments'),
        ]),
        Align(alignment: AlignmentDirectional.centerEnd, child: TextButton(onPressed: () => goToTab(1), style: TextButton.styleFrom(foregroundColor: Colors.white), child: Text(tr('مشاهده برنامه', "View timetable")))),
      ])),
      const SizedBox(height: 22),
      SectionTitle(tr('دسترسی سریع', "Quick actions")),
      Row(children: [
        Expanded(child: _QuickAction(icon: Icons.add_task, text: tr('فعالیت جدید', "New activity"), onTap: () => showTaskEditor(context, store))),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.event_available, text: tr('رویداد جدید', "New event"), onTap: () => showEventEditor(context, store))),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.book_outlined, text: tr('درس‌ها', "Courses"), onTap: () => goToTab(2))),
      ]),
      const SizedBox(height: 24),
      SectionTitle(tr('کلاس‌های امروز', "Today's classes"), trailing: tr('برنامه هفتگی', "Weekly timetable"), onTap: () => goToTab(1)),
      if (meetings.isEmpty) ContentCard(child: Text(tr('برای امروز کلاسی ثبت نشده است.', "No classes scheduled for today."))),
      ...meetings.map((m) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: store, courseId: m.course.id))),
        child: Row(children: [
          Container(width: 5, height: 50, decoration: BoxDecoration(color: m.course.color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.course.name, style: Theme.of(context).textTheme.titleMedium),
            Text('${m.course.room} • ${m.course.instructor}', style: Theme.of(context).textTheme.bodySmall),
          ])), Text('${clockTime(m.meeting.start)} – ${clockTime(m.meeting.end)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ))),
      const SizedBox(height: 12),
      SectionTitle(tr('موعدهای نزدیک', "Upcoming deadlines"), trailing: tr('همه درس‌ها', "All courses"), onTap: () => goToTab(2)),
      if (pending.isEmpty) ContentCard(child: Text(tr('همه فعالیت‌ها انجام شده‌اند.', "All activities are completed."))),
      ...pending.take(4).map((t) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: store, courseId: t.courseId))), child: Row(children: [
        Checkbox(value: t.done, onChanged: (_) => store.toggleTask(t)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.title, style: Theme.of(context).textTheme.titleMedium),
          Text('${store.findCourse(t.courseId)?.name ?? ''} • ${kindName(t.kind)}', style: Theme.of(context).textTheme.bodySmall),
          if (t.extensions.isNotEmpty) Text(tr('تمدید تا ${dateText(t.deadline)}', "Extended until ${dateText(t.deadline)}"), style: TextStyle(color: Theme.of(context).colorScheme.primary)),
          if (t.kind == 'assignment' && t.items.isNotEmpty) Text(tr('پیشرفت: ${t.items.where((i) => i.done).length} / ${t.items.length}', "Progress: ${t.items.where((i) => i.done).length} / ${t.items.length}"), style: Theme.of(context).textTheme.bodySmall),
        ])),
        Text(dateText(t.deadline), style: TextStyle(fontSize: 11, color: t.deadline.isBefore(dateOnly(today)) ? Colors.red : AppColors.muted)),
      ])))),
      const SizedBox(height: 12),
      SectionTitle(tr('رویدادهای آینده', "Upcoming events"), trailing: tr('همه رویدادها', "All events"), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventsPage(store: store)))),
      if (soon.isEmpty) ContentCard(child: Text(tr('رویدادی در آینده ثبت نشده است.', "No upcoming events."))),
      ...soon.take(2).map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => showEventEditor(context, store, existing: e), child: Row(children: [
        const Icon(Icons.event_note, color: AppColors.indigo), const SizedBox(width: 12),
        Expanded(child: Text(e.title, style: Theme.of(context).textTheme.titleMedium)),
        Text(dateText(e.date), style: Theme.of(context).textTheme.bodySmall),
      ])))),
    ]));
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
      Text(label, maxLines: 2, style: const TextStyle(color: Colors.white70, fontSize: 10)),
    ]),
  ));
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.text, required this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  @override Widget build(BuildContext context) => ContentCard(onTap: onTap, padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8), child: Column(children: [
    Icon(icon, size: 26, color: AppColors.indigo), const SizedBox(height: 7),
    Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
  ]));
}
