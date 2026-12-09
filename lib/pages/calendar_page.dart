import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';
import '../core/persian_dates.dart';
import 'events_page.dart';
import 'course_detail_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({required this.store, super.key});
  final AppStore store;
  @override State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selected = dateOnly(DateTime.now());
  DateTime get monthStart => AppLocale.english ? DateTime(selected.year,selected.month) : PersianDate.fromDate(selected).shiftMonth(0).toDate();
  bool weekly = false;
  String filter = 'all', courseFilter = 'all';
  void changeMonth(int offset) => setState(() {
    if (weekly) { selected = DateTime(selected.year,selected.month,selected.day+offset*7); }
    else { selected = AppLocale.english ? DateTime(selected.year,selected.month+offset) : PersianDate.fromDate(selected).shiftMonth(offset).toDate(); }
  });

  @override Widget build(BuildContext context) {
    final first = widget.store.weekStart;
    final startOffset = weekly ? 0 : (weekdayIndex(monthStart) - first) % 7;
    final lastDay = weekly ? 7 : AppLocale.english ? DateTime(monthStart.year,monthStart.month+1,0).day : PersianDate.fromDate(monthStart).daysInMonth;
    final monthTitle = AppLocale.english ? MaterialLocalizations.of(context).formatMonthYear(monthStart) : '${persianMonths[PersianDate.fromDate(monthStart).month-1]} ${PersianDate.fromDate(monthStart).year}';
    final cellCount = weekly ? 7 : ((startOffset+lastDay+6)~/7)*7;
    final weekStart=DateTime(selected.year,selected.month,selected.day-(weekdayIndex(selected)-first)%7);
    if(courseFilter!='all' && widget.store.findCourse(courseFilter)==null) courseFilter='all';
    final selectionEvents = widget.store.events.where((e)=>dateOnly(e.date)==selected && (filter=='all'||filter=='event') && courseFilter=='all').toList()..sort((a,b)=>a.start.compareTo(b.start));
    bool matches(AcademicTask t) => (filter=='all'||filter==t.kind) && (courseFilter=='all'||courseFilter==t.courseId);
    final selectionTasks=widget.store.tasks.where((t)=>matches(t)&&dateOnly(t.deadline)==selected).toList();
    final selectionPhases=[for(final t in widget.store.tasks.where(matches)) for(final p in t.phases) if(dateOnly(p.deadline)==selected) (task:t,phase:p)];
    List<({Course course, ClassMeeting meeting})> classesOn(DateTime d) {
      if (filter != 'all' && filter != 'class') return [];
      if (widget.store.termStart != null && d.isBefore(dateOnly(widget.store.termStart!))) return [];
      if (widget.store.termEnd != null && d.isAfter(dateOnly(widget.store.termEnd!))) return [];
      return <({Course course, ClassMeeting meeting})>[for (final c in widget.store.courses)
        if (courseFilter == 'all' || courseFilter == c.id)
          for (final m in c.meetings)
            if (m.day == weekdayIndex(d)) (course:c, meeting:m)]
        ..sort((a,b) => a.meeting.start.compareTo(b.meeting.start));
    }
    final selectionClasses = classesOn(selected);
    bool hasActivity(DateTime d) => classesOn(d).isNotEmpty || widget.store.events.any((e)=>dateOnly(e.date)==d && (filter=='all'||filter=='event') && courseFilter=='all') || widget.store.tasks.any((t)=>matches(t)&&(dateOnly(t.deadline)==d||t.phases.any((p)=>dateOnly(p.deadline)==d)));
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 28), children: [
      Row(children: [
        Expanded(child: Text(tr('تقویم', "Calendar"), style: Theme.of(context).textTheme.headlineMedium)),
        IconButton.filledTonal(onPressed: () => showEventEditor(context, widget.store, initialDate: selected), icon: const Icon(Icons.add), tooltip: tr('رویداد جدید', "New event")),
      ]),
      const SizedBox(height: 6),
      Text(tr('رویدادها و موعدهای درسی در یک نگاه', "Events and deadlines at a glance"), style: Theme.of(context).textTheme.bodySmall),
      Wrap(spacing:8,children:[ChoiceChip(label:Text(tr('ماهانه', "Monthly")),selected:!weekly,onSelected:(_)=>setState(()=>weekly=false)),ChoiceChip(label:Text(tr('هفتگی', "Weekly")),selected:weekly,onSelected:(_)=>setState(()=>weekly=true))]),
      DropdownButtonFormField<String>(key:ValueKey(filter),initialValue:filter,decoration:InputDecoration(labelText:tr('نوع فعالیت', "Activity type")),items:[DropdownMenuItem(value:'all',child:Text(tr('همه', "All"))),for(final k in ['assignment','project','exam','quiz']) DropdownMenuItem(value:k,child:Text(kindName(k))),DropdownMenuItem(value:'event',child:Text(tr('رویداد', "Event"))),DropdownMenuItem(value:'class',child:Text(tr('کلاس', "Class")))],onChanged:(v)=>setState(()=>filter=v??'all')),
      DropdownButtonFormField<String>(key:ValueKey(widget.store.courses.map((c)=>c.id).join(',')),initialValue:widget.store.findCourse(courseFilter)==null?'all':courseFilter,decoration:InputDecoration(labelText:tr('درس', "Course")),items:[DropdownMenuItem(value:'all',child:Text(tr('همه درس‌ها', "All courses"))),for(final c in widget.store.courses) DropdownMenuItem(value:c.id,child:Text(c.name,overflow:TextOverflow.ellipsis))],isExpanded:true,onChanged:(v)=>setState(()=>courseFilter=v??'all')),
      const SizedBox(height: 22),
      ContentCard(child: Column(children: [
        Row(children: [
          IconButton(onPressed: () => changeMonth(-1), icon: Icon(AppLocale.english ? Icons.chevron_left : Icons.chevron_right)),
          Expanded(child: Text(monthTitle, style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center)),
          IconButton(onPressed: () => changeMonth(1), icon: Icon(AppLocale.english ? Icons.chevron_right : Icons.chevron_left)),
          TextButton(onPressed: () => setState(() { selected = dateOnly(DateTime.now()); }), child: Text(tr('امروز', "Today"))),
        ]),
        const SizedBox(height: 12),
        Row(children: [for (int i=0; i<7; i++) Expanded(child: Center(child: Text(dayNames[(i+first)%7].substring(0, AppLocale.english ? 2 : 1), style: const TextStyle(fontSize: 12, color: AppColors.muted))))]),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 3, mainAxisSpacing: 4, childAspectRatio: 1.02),
          itemCount: cellCount,
          itemBuilder: (context, i) {
            final number = i - startOffset + 1;
            if (number < 1 || number > lastDay) return const SizedBox.shrink();
            final date = weekly ? DateTime(weekStart.year,weekStart.month,weekStart.day+number-1) : DateTime(monthStart.year,monthStart.month,monthStart.day+number-1);
            final isSelected = selected == date;
            final isToday = dateOnly(DateTime.now()) == date;
            return InkWell(borderRadius: BorderRadius.circular(10), onTap: () => setState(() { selected = date; }), child: Container(
              decoration: BoxDecoration(color: isSelected ? AppColors.indigo : (isToday ? AppColors.indigo.withValues(alpha: .08) : Colors.transparent), borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${AppLocale.english ? date.day : PersianDate.fromDate(date).day}', style: TextStyle(fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface)),
                const SizedBox(height: 4),
                if (hasActivity(date)) Container(width: 5, height: 5, decoration: BoxDecoration(color: isSelected ? Colors.white : AppColors.indigo, shape: BoxShape.circle)) else const SizedBox(height: 5),
              ]),
            ));
          },
        ),
      ])),
      const SizedBox(height: 22),
      SectionTitle(tr('فعالیت‌های ${dateText(selected)}', "Activities for ${dateText(selected)}"), trailing: tr('همه رویدادها', "All events"), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventsPage(store: widget.store)))),
      if (selectionEvents.isEmpty && selectionTasks.isEmpty && selectionPhases.isEmpty && selectionClasses.isEmpty) ContentCard(child: Text(tr('برای این روز فعالیتی ثبت نشده است.', "No activities scheduled for this day."))),
      for (final entry in selectionClasses) Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailPage(store: widget.store, courseId: entry.course.id))),
        child: ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.school_outlined,color:entry.course.color), title: Text(entry.course.name), subtitle: Text('${clockTime(entry.meeting.start)} – ${clockTime(entry.meeting.end)} | ${entry.course.room}')),
      )),
      ...selectionEvents.map((e) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => showEventEditor(context, widget.store, existing: e), child: Row(children: [
        const Icon(Icons.event, color: AppColors.indigo), const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(e.title, style: Theme.of(context).textTheme.titleMedium), Text('${clockTime(e.start)} – ${clockTime(e.end)} | ${e.location}', style: Theme.of(context).textTheme.bodySmall)])),
        const Icon(Icons.edit_outlined, size: 18, color: AppColors.muted),
      ])))),
      for(final entry in selectionPhases) ContentCard(onTap:()=>showTaskEditor(context,widget.store,existing:entry.task),child:ListTile(leading:const Icon(Icons.flag_outlined),title:Text(entry.phase.title),subtitle:Text(entry.task.title))),
      ...selectionTasks.map((t) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ContentCard(onTap: () => showTaskEditor(context, widget.store, existing:t), child: Row(children: [
        Icon(t.done ? Icons.check_circle : Icons.assignment_outlined, color: t.done ? Colors.green : Colors.orange), const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t.title, style: Theme.of(context).textTheme.titleMedium), Text('${kindName(t.kind)} | ${widget.store.findCourse(t.courseId)?.name ?? ''}', style: Theme.of(context).textTheme.bodySmall)])),
        const Icon(Icons.chevron_left, color: AppColors.muted),
      ])))),
    ]));
  }
}
