import '../core/locale.dart';
import '../core/device_files.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../core/editor_routes.dart';

import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../core/persian_dates.dart';

const _palette = [0xFF2563EB, 0xFF10A48A, 0xFFFF9860, 0xFF3E8AD8, 0xFFD35B9F];

class _MeetingDraft {
  _MeetingDraft(this.id, {required this.day, required this.start, required this.end});
  final String id;
  int day;
  int start;
  int end;
  ClassMeeting toMeeting() => ClassMeeting(day: day, start: start, end: end);
}

Future<void> showCourseEditor(BuildContext context, AppStore store, {Course? existing}) async {
  final name = TextEditingController(text: existing?.name ?? '');
  final code = TextEditingController(text: existing?.code ?? '');
  final instructor = TextEditingController(text: existing?.instructor ?? '');
  final room = TextEditingController(text: existing?.room ?? '');
  final grade = TextEditingController(text: existing?.grade?.toString() ?? '');
  final formKey = GlobalKey<FormState>();
  int units = existing?.units ?? 3;
  int color = existing?.colorValue ?? _palette[store.courses.length % _palette.length];
  int sequence = 0;
  final meetings = [
    for (final m in existing?.meetings ?? [const ClassMeeting(day: 0, start: 540, end: 630)])
      _MeetingDraft('meeting-${sequence++}', day: m.day, start: m.start, end: m.end),
  ];

  await showEditorSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setState) =>
      SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(existing == null ? tr('افزودن درس', "Add course") : tr('ویرایش درس', "Edit course"), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 18),
          TextFormField(controller: name, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: tr('نام درس', "Course name")), validator: _required),
          const SizedBox(height: 12),
          TextFormField(controller: code, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: tr('کد درس', "Course code")), validator: _required),
          TextFormField(controller:grade,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:InputDecoration(labelText:tr('نمره نهایی (اختیاری، ۰ تا ۲۰)', "Final grade (optional, 0 to 20)")),validator:(v){if(v==null||v.trim().isEmpty)return null;final n=double.tryParse(v);return n==null||!n.isFinite||n<0||n>20?tr('نمره معتبر وارد کنید.', "Enter a valid grade."):null;}),
          const SizedBox(height: 12),
          TextFormField(controller: instructor, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: tr('نام استاد', "Instructor name"))),
          const SizedBox(height: 12),
          TextFormField(controller: room, decoration: InputDecoration(labelText: tr('محل کلاس', "Classroom"))),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(initialValue: units, decoration: InputDecoration(labelText: tr('تعداد واحد', "Credits")),
            items: [1, 2, 3, 4, 5, 6].map((u) => DropdownMenuItem(value: u, child: Text(tr('$u واحد', "$u credits")))).toList(),
            onChanged: (v) => setState(() => units = v ?? units)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text(tr('جلسات هفتگی', "Weekly sessions"), style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(onPressed: meetings.length >= 14 ? null : () => setState(() {
              meetings.add(_MeetingDraft('meeting-${sequence++}', day: 0, start: 540, end: 630));
            }), icon: const Icon(Icons.add_circle_outline), label: Text(tr('افزودن جلسه', "Add session"))),
          ]),
          const SizedBox(height: 8),
          for (final slot in meetings)
            Padding(key: ValueKey(slot.id), padding: const EdgeInsets.only(bottom: 10), child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Row(children: [
                  Expanded(child: DropdownButtonFormField<int>(
                    initialValue: slot.day,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: tr('روز کلاس', "Class day")),
                    items: List.generate(7, (i) => DropdownMenuItem(value: i, child: Text(dayNames[i]))),
                    onChanged: (v) => setState(() => slot.day = v ?? slot.day),
                  )),
                  IconButton(tooltip: tr('حذف جلسه', "Remove session"), onPressed: meetings.length == 1 ? null : () => setState(() => meetings.remove(slot)),
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent)),
                ]),
                const SizedBox(height: 9),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<int>(initialValue: slot.start, isExpanded: true,
                    decoration: InputDecoration(labelText: tr('ساعت شروع', "Start time")),
                    items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(),
                    onChanged: (v) => setState(() => slot.start = v ?? slot.start))),
                  const SizedBox(width: 10),
                  Expanded(child: DropdownButtonFormField<int>(initialValue: slot.end, isExpanded: true,
                    decoration: InputDecoration(labelText: tr('ساعت پایان', "End time")),
                    items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(),
                    onChanged: (v) => setState(() => slot.end = v ?? slot.end))),
                ]),
              ]),
            )),
          const SizedBox(height: 10),
          Text(tr('رنگ درس', "Course color"), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: _palette.map((c) => InkWell(
            onTap: () => setState(() => color = c),
            borderRadius: BorderRadius.circular(30),
            child: Container(width: 38, height: 38, alignment: Alignment.center,
              decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle,
                border: Border.all(color: color == c ? AppColors.deep : Colors.transparent, width: 2.5)),
              child: color == c ? const Icon(Icons.check, size: 20, color: Colors.white) : null),
          )).toList()),
          const SizedBox(height: 22),
          FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            if (meetings.any((m) => m.end <= m.start)) {
              _error(context, tr('ساعت پایان هر جلسه باید بعد از شروع آن باشد.', "Each session must end after it starts."));
              return;
            }
            for (int i = 0; i < meetings.length; i++) {
              for (int j = i + 1; j < meetings.length; j++) {
                final a = meetings[i]; final b = meetings[j];
                if (a.day == b.day && a.start < b.end && b.start < a.end) {
                  _error(context, tr('جلسات یک درس نباید با یکدیگر تداخل داشته باشند.', "Sessions of the same course must not overlap."));
                  return;
                }
              }
            }
            final course = Course(
              id: existing?.id ?? store.newId(), name: name.text.trim(), code: code.text.trim(),
              instructor: instructor.text.trim(), room: room.text.trim(), units: units,
              colorValue: color, meetings: meetings.map((m) => m.toMeeting()).toList(), grade:double.tryParse(grade.text.trim()),
            );
            final conflicts = store.conflictingCourses(course);
            if (conflicts.isNotEmpty) {
              final proceed = await showDialog<bool>(context: sheetContext, builder: (dialog) => AlertDialog(
                title: Text(tr('تداخل در برنامه', "Schedule conflict")),
                content: Text(tr('زمان این درس با ${conflicts.join('، ')} تداخل دارد. با این وجود ذخیره شود؟', "This course overlaps with ${conflicts.join(', ')}. Save anyway?")),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tr('بازگشت', "Back"))),
                  FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tr('ذخیره با تداخل', "Save despite conflict"))),
                ],
              ));
              if (proceed != true) return;
            }
            if (!sheetContext.mounted) return;
            store.upsertCourse(course);
            Navigator.pop(sheetContext);
          }, child: Text(tr('ذخیره درس', "Save course"))),
        ])),
      ),
    ),
  );
  name.dispose(); code.dispose(); instructor.dispose(); room.dispose(); grade.dispose();
}

Future<void> showTaskEditor(BuildContext context, AppStore store, {AcademicTask? existing, String? courseId}) async {
  if (store.courses.isEmpty) { _error(context, tr('ابتدا یک درس اضافه کنید.', "Add a course first.")); return; }
  final title = TextEditingController(text: existing?.title ?? '');
  final details = TextEditingController(text: existing?.details ?? '');
  final checklist = TextEditingController(text: existing?.items.map((i) => i.title).join('\n') ?? '');
  final room = TextEditingController(text: existing?.location ?? '');
  final seat = TextEditingController(text: existing?.seat ?? '');
  final topics = TextEditingController(text: existing?.topics ?? '');
  final formKey = GlobalKey<FormState>();
  String selectedCourse = existing?.courseId ?? courseId ?? store.courses.first.id;
  String kind = existing?.kind ?? 'assignment';
  String examType = existing?.examType ?? 'midterm';
  DateTime deadline = existing?.deadline ?? dateOnly(DateTime.now()).add(const Duration(days: 1, hours: 23, minutes: 59));
  if(existing!=null && existing.createdAt==null && deadline.hour==0 && deadline.minute==0 && existing.extensions.isEmpty) {deadline=DateTime(deadline.year,deadline.month,deadline.day,23,59);}
  int prep = existing?.prep ?? 0;
  int reminder = existing?.reminderMinutes ?? -1;
  final phases = [...?existing?.phases];
  await showEditorSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(existing == null ? tr('فعالیت درسی جدید', "New academic activity") : tr('ویرایش فعالیت', "Edit activity"), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextFormField(controller: title, decoration: InputDecoration(labelText: tr('عنوان فعالیت', "Activity title")), validator: _required),
        DropdownButtonFormField<String>(initialValue: selectedCourse, isExpanded: true, decoration: InputDecoration(labelText: tr('درس', "Course")), items: store.courses.map((c) => DropdownMenuItem(value:c.id,child:Text(c.name,overflow:TextOverflow.ellipsis))).toList(), onChanged: existing == null ? (v) => setState(() => selectedCourse=v ?? selectedCourse) : null),
        DropdownButtonFormField<String>(initialValue: kind, decoration: InputDecoration(labelText:tr('نوع فعالیت', "Activity type")), items: ['assignment','project','exam','quiz'].map((k)=>DropdownMenuItem(value:k,child:Text(kindName(k)))).toList(), onChanged: (v)=>setState(()=>kind=v ?? kind)),
        OutlinedButton.icon(onPressed: () async { final d=await pickPersianDate(context,deadline); if(d!=null && context.mounted) setState(()=>deadline=DateTime(d.year,d.month,d.day,deadline.hour,deadline.minute)); },icon:const Icon(Icons.event),label:Text(tr('موعد: ${dateText(deadline)}', "Due: ${dateText(deadline)}"))),
        OutlinedButton.icon(onPressed: () async { final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(deadline)); if(t!=null && context.mounted) setState(()=>deadline=DateTime(deadline.year,deadline.month,deadline.day,t.hour,t.minute)); },icon:const Icon(Icons.access_time),label:Text(tr('ساعت: ${clockTime(deadline.hour*60+deadline.minute)}', "Time: ${clockTime(deadline.hour*60+deadline.minute)}"))),
        TextFormField(controller: details, decoration: InputDecoration(labelText:tr('توضیحات', "Description")),maxLines:3),
        if(kind=='assignment') ...[const SizedBox(height:12),TextFormField(controller:checklist,decoration:InputDecoration(labelText:tr('سؤال‌ها / چک‌لیست (هر خط یک مورد)', "Questions / checklist (one per line)")),minLines:3,maxLines:8)],
        if(kind=='project') ...[
          const SizedBox(height:12), Text(tr('فازهای پروژه', "Project phases"),style:Theme.of(context).textTheme.titleMedium),
          for(int i=0;i<phases.length;i++) ListTile(title:Text(phases[i].title),subtitle:Text(dateText(phases[i].deadline)),onTap:() async {final p=await _phaseEditor(context,store,phases[i]);if(p!=null && context.mounted)setState(()=>phases[i]=p);},trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>phases.removeAt(i)))),
          OutlinedButton.icon(onPressed:() async {final p=await _phaseEditor(context,store,null);if(p!=null && context.mounted)setState(()=>phases.add(p));},icon:const Icon(Icons.add),label:Text(tr('افزودن فاز', "Add phase"))),
        ],
        if(kind=='exam' || kind=='quiz') ...[
          if(kind=='exam') DropdownButtonFormField<String>(initialValue:examType,decoration:InputDecoration(labelText:tr('نوع آزمون', "Assessment type")),items:[DropdownMenuItem(value:'midterm',child:Text(tr('میان‌ترم', "Midterm"))),DropdownMenuItem(value:'final',child:Text(tr('پایان‌ترم', "Final exam")))],onChanged:(v)=>setState(()=>examType=v ?? examType)),
          TextFormField(controller:room,decoration:InputDecoration(labelText:tr('مکان آزمون', "Exam location"))),
          TextFormField(controller:seat,decoration:InputDecoration(labelText:tr('شماره صندلی', "Seat number"))),
          TextFormField(controller:topics,decoration:InputDecoration(labelText:tr('محدوده مطالب', "Study topics"))),
          Text(tr('آمادگی: $prep٪', "Preparation: $prep%")), Slider(value:prep.toDouble(),min:0,max:100,divisions:20,onChanged:(v)=>setState(()=>prep=v.round())),
        ],
        reminderPicker(reminder,(v)=>setState(()=>reminder=v)),
        const SizedBox(height:16),
        FilledButton(onPressed:(){
          if(!formKey.currentState!.validate())return;
          final items=_mergeItems(checklist.text,existing?.items ?? []);
          final history=existing?.extensions ?? [];
          if(history.isNotEmpty && deadline!=existing!.deadline){_error(context,tr('برای تغییر موعد تمدیدشده از گزینه تمدید استفاده کنید.', "Use Extend deadline to change an extended due date."));return;}
          store.upsertTask(AcademicTask(id:existing?.id ?? store.newId(),courseId:selectedCourse,title:title.text.trim(),kind:kind,deadline:deadline,details:details.text.trim(),done:existing?.done ?? false,createdAt:existing?.createdAt ?? DateTime.now(),originalDeadline:existing?.originalDeadline,extensions:history,items:kind=='assignment'?items:[],phases:kind=='project'?phases:[],examType:examType,location:room.text.trim(),seat:seat.text.trim(),topics:topics.text.trim(),prep:prep,reminderMinutes:reminder));
          Navigator.pop(sheetContext);
        },child:Text(tr('ذخیره فعالیت', "Save activity"))),
      ])),
    )),
  );
  for(final c in [title,details,checklist,room,seat,topics]) { c.dispose(); }
}
List<ChecklistItem> _mergeItems(String input,List<ChecklistItem> old) => input.split('\n').map((x)=>x.trim()).where((x)=>x.isNotEmpty).toSet().map((x)=>ChecklistItem(x,done:old.any((i)=>i.title==x && i.done))).toList();
Widget reminderPicker(int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(initialValue:const [-1,0,5,15,30,60,1440,10080].contains(value)?value:-1,decoration:InputDecoration(labelText:tr('یادآوری', "Reminder")),items:[DropdownMenuItem(value:-1,child:Text(tr('بدون یادآوری', "No reminder"))),DropdownMenuItem(value:0,child:Text(tr('زمان پیش‌فرض', "Default time"))),DropdownMenuItem(value:5,child:Text(tr('۵ دقیقه قبل', "5 minutes before"))),DropdownMenuItem(value:15,child:Text(tr('۱۵ دقیقه قبل', "15 minutes before"))),DropdownMenuItem(value:30,child:Text(tr('۳۰ دقیقه قبل', "30 minutes before"))),DropdownMenuItem(value:60,child:Text(tr('۱ ساعت قبل', "1 hour before"))),DropdownMenuItem(value:1440,child:Text(tr('۱ روز قبل', "1 day before"))),DropdownMenuItem(value:10080,child:Text(tr('۱ هفته قبل', "1 week before")))],onChanged:(v){if(v!=null)onChanged(v);});
Future<ProjectPhase?> _phaseEditor(BuildContext context, AppStore store, ProjectPhase? existing) async {
  final title=TextEditingController(text:existing?.title ?? '');
  final details=TextEditingController(text:existing?.details ?? '');
  final items=TextEditingController(text:existing?.items.map((x)=>x.title).join('\n') ?? '');
  var deadline=existing?.deadline ?? DateTime.now().add(const Duration(days:1));
  final result=await showEditorDialog<ProjectPhase>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:Text(tr('فاز پروژه', "Project phase")),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:InputDecoration(labelText:tr('عنوان فاز', "Phase title"))),TextField(controller:details,decoration:InputDecoration(labelText:tr('توضیحات', "Description"))),TextField(controller:items,decoration:InputDecoration(labelText:tr('وظایف (هر خط یک مورد)', "Tasks (one per line)")),minLines:3,maxLines:6),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,deadline);if(d!=null && context.mounted)setState(()=>deadline=DateTime(d.year,d.month,d.day,deadline.hour,deadline.minute));},child:Text(dateText(deadline))),OutlinedButton(onPressed:() async {final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(deadline));if(t!=null && context.mounted)setState(()=>deadline=DateTime(deadline.year,deadline.month,deadline.day,t.hour,t.minute));},child:Text(clockTime(deadline.hour*60+deadline.minute)))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:Text(tr('انصراف', "Cancel"))),FilledButton(onPressed:(){if(title.text.trim().isEmpty)return;Navigator.pop(dialog,ProjectPhase(id:existing?.id ?? store.newId(),title:title.text.trim(),deadline:deadline,details:details.text.trim(),items:_mergeItems(items.text,existing?.items ?? []),done:existing?.done ?? false));},child:Text(tr('ذخیره', "Save")))])));
  title.dispose();details.dispose();items.dispose();return result;
}
Future<void> extendTask(BuildContext context,AppStore store,AcademicTask task) async {
  var deadline=task.deadline.add(const Duration(days:1));
  final reason=TextEditingController();
  await showEditorDialog<void>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:Text(tr('تمدید مهلت', "Extend deadline")),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(tr('موعد اولیه: ${dateText(task.initialDeadline)}', "Original deadline: ${dateText(task.initialDeadline)}")),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,deadline);if(d!=null && context.mounted)setState(()=>deadline=DateTime(d.year,d.month,d.day,task.deadline.hour,task.deadline.minute));},child:Text(tr('موعد جدید: ${dateText(deadline)}', "New deadline: ${dateText(deadline)}"))),TextField(controller:reason,decoration:InputDecoration(labelText:tr('دلیل تمدید (اختیاری)', "Extension reason (optional)")))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:Text(tr('انصراف', "Cancel"))),FilledButton(onPressed:(){if(!deadline.isAfter(task.deadline)){_error(context,tr('موعد جدید باید بعد از موعد فعلی باشد.', "The new deadline must be later than the current deadline."));return;}store.upsertTask(task.copyWith(deadline:deadline,originalDeadline:task.initialDeadline,extensions:[...task.extensions,DeadlineExtension(deadline,reason.text.trim())]));Navigator.pop(dialog);},child:Text(tr('تمدید', "Extend")))])));
  reason.dispose();
}

Future<void> showEventEditor(BuildContext context, AppStore store, {CampusEvent? existing, DateTime? initialDate}) async {
  final title = TextEditingController(text: existing?.title ?? '');
  final location = TextEditingController(text: existing?.location ?? '');
  final notes = TextEditingController(text: existing?.notes ?? '');
  final organizer = TextEditingController(text: existing?.organizer ?? '');
  String poster = existing?.poster ?? '';
  int reminder = existing?.reminderMinutes ?? -1;
  final formKey = GlobalKey<FormState>();
  DateTime date = existing?.date ?? initialDate ?? dateOnly(DateTime.now());
  int start = existing?.start ?? 600;
  int end = existing?.end ?? 660;
  String kind = existing?.kind ?? 'personal';
  await showEditorSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(builder: (context, setState) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(existing == null ? tr('رویداد جدید', "New event") : tr('ویرایش رویداد', "Edit event"), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 18),
        TextFormField(controller: title, decoration: InputDecoration(labelText: tr('عنوان رویداد', "Event title")), validator: _required),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: kind, decoration: InputDecoration(labelText: tr('دسته رویداد', "Event category")),
          items: eventKinds.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => kind = v ?? kind)),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () async {
          final picked = await pickPersianDate(context, date);
          if (picked != null && context.mounted) setState(() => date = picked);
        }, icon: const Icon(Icons.calendar_month_outlined), label: Text(tr('تاریخ: ${dateText(date)}', "Date: ${dateText(date)}"))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int>(initialValue: start, isExpanded: true, decoration: InputDecoration(labelText: tr('شروع', "Start")),
            items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(), onChanged: (v) => setState(() => start = v ?? start))),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<int>(initialValue: end, isExpanded: true, decoration: InputDecoration(labelText: tr('پایان', "End")),
            items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(), onChanged: (v) => setState(() => end = v ?? end))),
        ]),
        const SizedBox(height: 12),
        TextFormField(controller: location, decoration: InputDecoration(labelText: tr('مکان رویداد', "Event location"))),
        const SizedBox(height: 12),
        TextFormField(controller: notes, decoration: InputDecoration(labelText: tr('یادداشت', "Notes")), maxLines: 3),
        TextFormField(controller: organizer, decoration: InputDecoration(labelText: tr('برگزارکننده', "Organizer"))),
        if (DeviceFiles.imageBytes(poster) != null) ...[
          const SizedBox(height:8), Image.memory(DeviceFiles.imageBytes(poster)!,height:140,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)),
          TextButton(onPressed:()=>setState(()=>poster=''),child:Text(tr('حذف پوستر','Remove poster'))),
        ],
        OutlinedButton.icon(onPressed:() async {
          try { final image=await DeviceFiles.pickImage(); if(image!=null && context.mounted) setState(()=>poster=image); }
          on PlatformException { if(context.mounted) _error(context,tr('انتخاب تصویر ممکن نبود.','Could not select image.')); }
          on MissingPluginException { if(context.mounted) _error(context,tr('انتخاب تصویر در دسترس نیست.','Image picker unavailable.')); }
        },icon:const Icon(Icons.image_outlined),label:Text(tr('انتخاب پوستر','Choose poster'))),
        reminderPicker(reminder, (v) => setState(() => reminder = v)),
        const SizedBox(height: 20),
        FilledButton(onPressed: () {
          if (!formKey.currentState!.validate()) return;
          if (end <= start) { _error(context, tr('زمان پایان باید بعد از شروع رویداد باشد.', "The event must end after it starts.")); return; }
          store.upsertEvent(CampusEvent(id: existing?.id ?? store.newId(), title: title.text.trim(), date: dateOnly(date), start: start, end: end,
            location: location.text.trim(), kind: kind, notes: notes.text.trim(), organizer: organizer.text.trim(), reminderMinutes: reminder, poster:poster));
          Navigator.pop(sheetContext);
        }, child: Text(tr('ذخیره رویداد', "Save event"))),
      ])),
    )),
  );
  title.dispose(); location.dispose(); notes.dispose(); organizer.dispose();
}

List<int> _timeOptions() => [for (int m = 360; m <= 1320; m += 30) m];
String? _required(String? value) => value == null || value.trim().isEmpty ? tr('این فیلد الزامی است', "This field is required") : null;
void _error(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
