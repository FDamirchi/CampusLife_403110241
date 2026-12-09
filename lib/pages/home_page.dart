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
    final completed = store.tasks.where((t) => t.done).length;
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('CampusLife', style: TextStyle(color: AppColors.indigo, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('سلام، ${store.studentName}', style: Theme.of(context).textTheme.headlineMedium),
          Text('${dayNames[weekdayIndex(today)]} | ${dateText(today)}', style: Theme.of(context).textTheme.bodySmall),
        ])),
        IconButton(tooltip:'جستجو',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>GlobalSearchPage(store:store))),icon:const Icon(Icons.search)),
        IconButton(tooltip:'یادآوری‌ها',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RemindersPage(store:store))),icon:const Icon(Icons.notifications_outlined)),
      ]),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: AppColors.indigo, borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('برنامه تحصیلی شما', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 12),
        Text('${store.courses.length} درس در ${store.semester}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        Row(children: [
          _SummaryMetric(label: 'کلاس امروز', count: meetings.length),
          const SizedBox(width: 12),
          _SummaryMetric(label: 'کارهای باقی‌مانده', count: pending.length),
          const SizedBox(width: 12),
          _SummaryMetric(label: 'انجام شده', count: completed),
        ]),
      ])),
      const SizedBox(height: 22),
      const SectionTitle('دسترسی سریع'),
      Row(children: [
        Expanded(child: _QuickAction(icon: Icons.add_task, text: 'فعالیت جدید', onTap: () => showTaskEditor(context, store))),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.event_available, text: 'رویداد جدید', onTap: () => showEventEditor(context, store))),
        const SizedBox(width: 10),
        Expanded(child: _QuickAction(icon: Icons.book_outlined, text: 'درس‌ها', onTap: () => goToTab(2))),
      ]),
      const SizedBox(height: 24),
      SectionTitle('کلاس‌های امروز', trailing: 'برنامه هفتگی', onTap: () => goToTab(1)),
      if (meetings.isEmpty) const ContentCard(child: Text('برای امروز کلاسی ثبت نشده است.')),
      ...meetings.map((m) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: store, courseId: m.course.id))),
        child: Row(children: [
          Container(width: 5, height: 50, decoration: BoxDecoration(color: m.course.color, borderRadius: BorderRadius.circular(5))),
          const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.course.name, style: Theme.of(context).textTheme.titleMedium),
            Text(m.course.room, style: Theme.of(context).textTheme.bodySmall),
          ])), Text('${clockTime(m.meeting.start)} – ${clockTime(m.meeting.end)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ]),
      ))),
      const SizedBox(height: 12),
      SectionTitle('موعدهای نزدیک', trailing: 'همه درس‌ها', onTap: () => goToTab(2)),
      if (pending.isEmpty) const ContentCard(child: Text('همه فعالیت‌ها انجام شده‌اند.')),
      ...pending.take(4).map((t) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: store, courseId: t.courseId))), child: Row(children: [
        Checkbox(value: t.done, onChanged: (_) => store.toggleTask(t)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.title, style: Theme.of(context).textTheme.titleMedium),
          Text('${store.findCourse(t.courseId)?.name ?? ''} • ${kindName(t.kind)}', style: Theme.of(context).textTheme.bodySmall),
        ])),
        Text(dateText(t.deadline), style: TextStyle(fontSize: 11, color: t.deadline.isBefore(dateOnly(today)) ? Colors.red : AppColors.muted)),
      ])))),
      const SizedBox(height: 12),
      SectionTitle('رویدادهای آینده', trailing: 'همه رویدادها', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventsPage(store: store)))),
      if (soon.isEmpty) const ContentCard(child: Text('رویدادی در آینده ثبت نشده است.')),
      ...soon.take(2).map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => showEventEditor(context, store, existing: e), child: Row(children: [
        const Icon(Icons.event_note, color: AppColors.indigo), const SizedBox(width: 12),
        Expanded(child: Text(e.title, style: Theme.of(context).textTheme.titleMedium)),
        Text(dateText(e.date), style: Theme.of(context).textTheme.bodySmall),
      ])))),
    ]));
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.count});
  final String label;
  final int count;
  @override Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$count', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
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
