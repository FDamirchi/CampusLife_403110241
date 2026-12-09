import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';
import '../core/persian_dates.dart';
import 'events_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({required this.store, super.key});
  final AppStore store;
  @override State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selected = dateOnly(DateTime.now());
  late PersianDate visibleMonth = PersianDate.fromDate(selected).shiftMonth(0);
  bool weekly = false;
  String filter = 'all', courseFilter = 'all';
  void changeMonth(int offset) => setState(() {
    if (weekly) { selected = DateTime(selected.year,selected.month,selected.day+offset*7); visibleMonth=PersianDate.fromDate(selected).shiftMonth(0); }
    else { visibleMonth=visibleMonth.shiftMonth(offset); selected=visibleMonth.toDate(); }
  });

  @override Widget build(BuildContext context) {
    final startOffset = weekly ? 0 : weekdayIndex(visibleMonth.toDate());
    final lastDay = weekly ? 7 : visibleMonth.daysInMonth;
    final cellCount = weekly ? 7 : ((startOffset+lastDay+6)~/7)*7;
    final weekStart=DateTime(selected.year,selected.month,selected.day-weekdayIndex(selected));
    if(courseFilter!='all' && widget.store.findCourse(courseFilter)==null) courseFilter='all';
    final selectionEvents = widget.store.events.where((e)=>dateOnly(e.date)==selected && (filter=='all'||filter=='event') && courseFilter=='all').toList()..sort((a,b)=>a.start.compareTo(b.start));
    bool matches(AcademicTask t) => (filter=='all'||filter==t.kind) && (courseFilter=='all'||courseFilter==t.courseId);
    final selectionTasks=widget.store.tasks.where((t)=>matches(t)&&dateOnly(t.deadline)==selected).toList();
    final selectionPhases=[for(final t in widget.store.tasks.where(matches)) for(final p in t.phases) if(dateOnly(p.deadline)==selected) (task:t,phase:p)];
    bool hasActivity(DateTime d) => widget.store.events.any((e)=>dateOnly(e.date)==d && (filter=='all'||filter=='event') && courseFilter=='all') || widget.store.tasks.any((t)=>matches(t)&&(dateOnly(t.deadline)==d||t.phases.any((p)=>dateOnly(p.deadline)==d)));
    return SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 28), children: [
      Row(children: [
        Expanded(child: Text('تقویم', style: Theme.of(context).textTheme.headlineMedium)),
        IconButton.filledTonal(onPressed: () => showEventEditor(context, widget.store, initialDate: selected), icon: const Icon(Icons.add), tooltip: 'رویداد جدید'),
      ]),
      const SizedBox(height: 6),
      Text('رویدادها و موعدهای درسی در یک نگاه', style: Theme.of(context).textTheme.bodySmall),
      Wrap(spacing:8,children:[ChoiceChip(label:const Text('ماهانه'),selected:!weekly,onSelected:(_)=>setState(()=>weekly=false)),ChoiceChip(label:const Text('هفتگی'),selected:weekly,onSelected:(_)=>setState(()=>weekly=true))]),
      DropdownButtonFormField<String>(key:ValueKey(filter),initialValue:filter,decoration:const InputDecoration(labelText:'نوع فعالیت'),items:[const DropdownMenuItem(value:'all',child:Text('همه')),for(final k in ['assignment','project','exam','quiz']) DropdownMenuItem(value:k,child:Text(kindName(k))),const DropdownMenuItem(value:'event',child:Text('رویداد'))],onChanged:(v)=>setState(()=>filter=v??'all')),
      DropdownButtonFormField<String>(key:ValueKey(widget.store.courses.map((c)=>c.id).join(',')),initialValue:widget.store.findCourse(courseFilter)==null?'all':courseFilter,decoration:const InputDecoration(labelText:'درس'),items:[const DropdownMenuItem(value:'all',child:Text('همه درس‌ها')),for(final c in widget.store.courses) DropdownMenuItem(value:c.id,child:Text(c.name,overflow:TextOverflow.ellipsis))],isExpanded:true,onChanged:(v)=>setState(()=>courseFilter=v??'all')),
      const SizedBox(height: 22),
      ContentCard(child: Column(children: [
        Row(children: [
          IconButton(onPressed: () => changeMonth(-1), icon: const Icon(Icons.chevron_right)),
          Expanded(child: Text('${persianMonths[visibleMonth.month-1]} ${visibleMonth.year}', style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center)),
          IconButton(onPressed: () => changeMonth(1), icon: const Icon(Icons.chevron_left)),
          TextButton(onPressed: () => setState(() { selected = dateOnly(DateTime.now()); visibleMonth = PersianDate.fromDate(selected).shiftMonth(0); }), child: const Text('امروز')),
        ]),
        const SizedBox(height: 12),
        Row(children: [for (final day in dayNames) Expanded(child: Center(child: Text(day.substring(0, 1), style: const TextStyle(fontSize: 12, color: AppColors.muted))))]),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, crossAxisSpacing: 3, mainAxisSpacing: 4, childAspectRatio: 1.02),
          itemCount: cellCount,
          itemBuilder: (context, i) {
            final number = i - startOffset + 1;
            if (number < 1 || number > lastDay) return const SizedBox.shrink();
            final date = weekly ? DateTime(weekStart.year,weekStart.month,weekStart.day+number-1) : PersianDate(visibleMonth.year,visibleMonth.month,number).toDate();
            final isSelected = selected == date;
            final isToday = dateOnly(DateTime.now()) == date;
            return InkWell(borderRadius: BorderRadius.circular(10), onTap: () => setState(() { selected = date; visibleMonth=PersianDate.fromDate(date).shiftMonth(0); }), child: Container(
              decoration: BoxDecoration(color: isSelected ? AppColors.indigo : (isToday ? AppColors.indigo.withValues(alpha: .08) : Colors.transparent), borderRadius: BorderRadius.circular(10)),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${PersianDate.fromDate(date).day}', style: TextStyle(fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal, color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface)),
                const SizedBox(height: 4),
                if (hasActivity(date)) Container(width: 5, height: 5, decoration: BoxDecoration(color: isSelected ? Colors.white : AppColors.indigo, shape: BoxShape.circle)) else const SizedBox(height: 5),
              ]),
            ));
          },
        ),
      ])),
      const SizedBox(height: 22),
      SectionTitle('فعالیت‌های ${dateText(selected)}', trailing: 'همه رویدادها', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventsPage(store: widget.store)))),
      if (selectionEvents.isEmpty && selectionTasks.isEmpty && selectionPhases.isEmpty) const ContentCard(child: Text('برای این روز فعالیتی ثبت نشده است.')),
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
