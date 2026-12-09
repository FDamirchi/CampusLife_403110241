import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/common.dart';
import '../widgets/editors.dart';

class CourseDetailPage extends StatefulWidget {
  const CourseDetailPage({required this.store, required this.courseId, super.key});
  final AppStore store;
  final String courseId;
  @override State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  String filter = 'all';
  @override Widget build(BuildContext context) => AnimatedBuilder(animation: widget.store, builder: (context, _) {
    final course = widget.store.findCourse(widget.courseId);
    if (course == null) return Scaffold(appBar: AppBar(title: Text(tr('درس حذف شده', "Course deleted"))), body: EmptyState(title: tr('این درس دیگر وجود ندارد', "This course no longer exists"), icon: Icons.info_outline));
    final all = widget.store.tasksForCourse(course.id);
    final filtered = all.where((t) => filter == 'all' || t.kind == filter).toList();
    return Scaffold(
      appBar: AppBar(title: Text(tr('جزئیات درس', "Course details")), actions: [
        IconButton(tooltip: tr('ویرایش درس', "Edit course"), onPressed: () => showCourseEditor(context, widget.store, existing: course), icon: const Icon(Icons.edit_outlined)),
        IconButton(tooltip: tr('حذف درس', "Delete course"), onPressed: () async { if (await confirmDelete(context, course.name)) { widget.store.removeCourse(course.id); if (context.mounted) Navigator.pop(context); } }, icon: const Icon(Icons.delete_outline)),
      ]),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => showTaskEditor(context, widget.store, courseId: course.id), icon: const Icon(Icons.add), label: Text(tr('فعالیت جدید', "New activity"))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 95), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: course.color, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(course.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text(tr('کد ${course.code} • ${course.units} واحد', "Code ${course.code} • ${course.units} credits"), style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Text(tr('استاد: ${course.instructor}', "Instructor: ${course.instructor}"), style: const TextStyle(color: Colors.white)),
          Text(tr('مکان: ${course.room}', "Room: ${course.room}"), style: const TextStyle(color: Colors.white)),
          for (final m in course.meetings) Text(tr('${dayNames[m.day]} | ${clockTime(m.start)} تا ${clockTime(m.end)}', "${dayNames[m.day]} | ${clockTime(m.start)} to ${clockTime(m.end)}"), style: const TextStyle(color: Colors.white)),
        ])),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: _CountCard(label: tr('کل فعالیت‌ها', "Total activities"), count: all.length)), const SizedBox(width: 12),
          Expanded(child: _CountCard(label: tr('تکمیل شده', "Completed"), count: all.where((t) => t.done).length)),
        ]),
        const SizedBox(height: 24),
        SectionTitle(tr('تکالیف، پروژه‌ها و آزمون‌ها', "Assignments, projects and exams")),
        SizedBox(height: 52, child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final option in [('all', tr('همه', "All")), ('assignment', tr('تکالیف', "Assignments")), ('project', tr('پروژه‌ها', "Projects")), ('exam', tr('امتحان‌ها', "Exams")), ('quiz', tr('کوییزها', "Quizzes"))])
            Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(option.$2), selected: filter == option.$1, onSelected: (_) => setState(() => filter = option.$1))),
        ])),
        const SizedBox(height: 12),
        if (filtered.isEmpty) ContentCard(child: Text(tr('فعالیتی در این بخش ثبت نشده است.', "No activities in this section."))),
        ...filtered.map((task) => Padding(padding: const EdgeInsets.only(bottom: 12), child: ContentCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Checkbox(value: task.done, onChanged: (_) => widget.store.toggleTask(task)),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(task.title, style: TextStyle(fontWeight: FontWeight.bold, decoration: task.done ? TextDecoration.lineThrough : null)),
              Text(tr('${kindName(task.kind)} • موعد: ${dateText(task.deadline)}', "${kindName(task.kind)} • Due: ${dateText(task.deadline)}"), style: Theme.of(context).textTheme.bodySmall),
            ])),
            PopupMenuButton<String>(tooltip: tr('گزینه‌ها', "Options"), onSelected: (v) async {
              if (v == 'edit') { showTaskEditor(context, widget.store, existing: task); }
              if (v == 'extend') { extendTask(context, widget.store, task); }
              if (v == 'delete' && await confirmDelete(context, task.title)) { widget.store.removeTask(task.id); }
            }, itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(tr('ویرایش', "Edit"))), PopupMenuItem(value: 'extend', child: Text(tr('تمدید مهلت', "Extend deadline"))), PopupMenuItem(value: 'delete', child: Text(tr('حذف', "Delete")))]),
          ]),
          if(task.createdAt!=null) Text(tr('تاریخ ثبت: ${dateText(task.createdAt!)}', "Created: ${dateText(task.createdAt!)}")),
          Text(task.status, style: TextStyle(color: task.done ? Colors.green : task.status == tr('دیرکرده', "Overdue") ? Colors.red : Theme.of(context).colorScheme.primary)),
          LinearProgressIndicator(value: task.progress),
          if (task.extensions.isNotEmpty) ...[Text(tr('موعد اولیه: ${dateText(task.initialDeadline)}', "Original deadline: ${dateText(task.initialDeadline)}")), for(final x in task.extensions) Text(tr('تمدید: ${dateText(x.date)} ${x.reason}', "Extension: ${dateText(x.date)} ${x.reason}"))],
          if (task.kind == 'assignment') for (int i=0;i<task.items.length;i++) CheckboxListTile(contentPadding:EdgeInsets.zero,title:Text(task.items[i].title),value:task.items[i].done,onChanged:(v){final items=[...task.items];items[i]=ChecklistItem(items[i].title,done:v ?? false);widget.store.upsertTask(task.copyWith(items:items));}),
          if (task.kind == 'project') for (int i=0;i<task.phases.length;i++) ExpansionTile(title:Text(task.phases[i].title),subtitle:Text(dateText(task.phases[i].deadline)),children:[Text(task.phases[i].details),CheckboxListTile(title:Text(tr('فاز تکمیل شد', "Phase completed")),value:task.phases[i].done,onChanged:(v){final phases=[...task.phases];phases[i]=phases[i].copyWith(done:v ?? false);widget.store.upsertTask(task.copyWith(phases:phases));}),for(int j=0;j<task.phases[i].items.length;j++) CheckboxListTile(title:Text(task.phases[i].items[j].title),value:task.phases[i].items[j].done,onChanged:(v){final phases=[...task.phases];final items=[...phases[i].items];items[j]=ChecklistItem(items[j].title,done:v ?? false);phases[i]=phases[i].copyWith(items:items,done:items.every((x)=>x.done));widget.store.upsertTask(task.copyWith(phases:phases));})]),
          if (task.kind=='exam' || task.kind=='quiz') ...[Text(tr('${task.kind== 'quiz' ? 'کوییز' : task.examType=='final' ? 'پایان‌ترم' : 'میان‌ترم'} | ${clockTime(task.deadline.hour*60+task.deadline.minute)}', "${task.kind== 'quiz' ? 'Quiz' : task.examType=='final' ? 'Final exam' : 'Midterm'} | ${clockTime(task.deadline.hour*60+task.deadline.minute)}")),Text(tr('مکان: ${task.location} | صندلی: ${task.seat}', "Room: ${task.location} | Seat: ${task.seat}")),Text(tr('مباحث: ${task.topics}', "Topics: ${task.topics}")),Text(tr('آمادگی: ${task.prep}٪', "Preparation: ${task.prep}%")),Slider(value:task.prep.toDouble(),min:0,max:100,divisions:20,onChanged:(v)=>widget.store.upsertTask(task.copyWith(prep:v.round())))],
          if (task.details.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(12, 7, 12, 0), child: Text(task.details, style: const TextStyle(color: AppColors.muted, fontSize: 12))),
        ])))),
      ]),
    );
  });
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.label, required this.count});
  final String label;
  final int count;
  @override Widget build(BuildContext context) => ContentCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('$count', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.indigo)),
    Text(label, style: Theme.of(context).textTheme.bodySmall),
  ]));
}
