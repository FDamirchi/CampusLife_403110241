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
          Text(existing == null ? 'افزودن درس' : 'ویرایش درس', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 18),
          TextFormField(controller: name, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'نام درس'), validator: _required),
          const SizedBox(height: 12),
          TextFormField(controller: code, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'کد درس'), validator: _required),
          TextFormField(controller:grade,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'نمره نهایی (اختیاری، ۰ تا ۲۰)'),validator:(v){if(v==null||v.trim().isEmpty)return null;final n=double.tryParse(v);return n==null||!n.isFinite||n<0||n>20?'نمره معتبر وارد کنید.':null;}),
          const SizedBox(height: 12),
          TextFormField(controller: instructor, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'نام استاد')),
          const SizedBox(height: 12),
          TextFormField(controller: room, decoration: const InputDecoration(labelText: 'محل کلاس')),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(initialValue: units, decoration: const InputDecoration(labelText: 'تعداد واحد'),
            items: [1, 2, 3, 4, 5, 6].map((u) => DropdownMenuItem(value: u, child: Text('$u واحد'))).toList(),
            onChanged: (v) => setState(() => units = v ?? units)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text('جلسات هفتگی', style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(onPressed: meetings.length >= 14 ? null : () => setState(() {
              meetings.add(_MeetingDraft('meeting-${sequence++}', day: 0, start: 540, end: 630));
            }), icon: const Icon(Icons.add_circle_outline), label: const Text('افزودن جلسه')),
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
                    decoration: const InputDecoration(labelText: 'روز کلاس'),
                    items: List.generate(7, (i) => DropdownMenuItem(value: i, child: Text(dayNames[i]))),
                    onChanged: (v) => setState(() => slot.day = v ?? slot.day),
                  )),
                  IconButton(tooltip: 'حذف جلسه', onPressed: meetings.length == 1 ? null : () => setState(() => meetings.remove(slot)),
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent)),
                ]),
                const SizedBox(height: 9),
                Row(children: [
                  Expanded(child: DropdownButtonFormField<int>(initialValue: slot.start, isExpanded: true,
                    decoration: const InputDecoration(labelText: 'ساعت شروع'),
                    items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(),
                    onChanged: (v) => setState(() => slot.start = v ?? slot.start))),
                  const SizedBox(width: 10),
                  Expanded(child: DropdownButtonFormField<int>(initialValue: slot.end, isExpanded: true,
                    decoration: const InputDecoration(labelText: 'ساعت پایان'),
                    items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(),
                    onChanged: (v) => setState(() => slot.end = v ?? slot.end))),
                ]),
              ]),
            )),
          const SizedBox(height: 10),
          Text('رنگ درس', style: Theme.of(context).textTheme.titleMedium),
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
              _error(context, 'ساعت پایان هر جلسه باید بعد از شروع آن باشد.');
              return;
            }
            for (int i = 0; i < meetings.length; i++) {
              for (int j = i + 1; j < meetings.length; j++) {
                final a = meetings[i]; final b = meetings[j];
                if (a.day == b.day && a.start < b.end && b.start < a.end) {
                  _error(context, 'جلسات یک درس نباید با یکدیگر تداخل داشته باشند.');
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
                title: const Text('تداخل در برنامه'),
                content: Text('زمان این درس با ${conflicts.join('، ')} تداخل دارد. با این وجود ذخیره شود؟'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('بازگشت')),
                  FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('ذخیره با تداخل')),
                ],
              ));
              if (proceed != true) return;
            }
            if (!sheetContext.mounted) return;
            store.upsertCourse(course);
            Navigator.pop(sheetContext);
          }, child: const Text('ذخیره درس')),
        ])),
      ),
    ),
  );
  name.dispose(); code.dispose(); instructor.dispose(); room.dispose(); grade.dispose();
}

Future<void> showTaskEditor(BuildContext context, AppStore store, {AcademicTask? existing, String? courseId}) async {
  if (store.courses.isEmpty) { _error(context, 'ابتدا یک درس اضافه کنید.'); return; }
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
        Text(existing == null ? 'فعالیت درسی جدید' : 'ویرایش فعالیت', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextFormField(controller: title, decoration: const InputDecoration(labelText: 'عنوان فعالیت'), validator: _required),
        DropdownButtonFormField<String>(initialValue: selectedCourse, isExpanded: true, decoration: const InputDecoration(labelText: 'درس'), items: store.courses.map((c) => DropdownMenuItem(value:c.id,child:Text(c.name,overflow:TextOverflow.ellipsis))).toList(), onChanged: existing == null ? (v) => setState(() => selectedCourse=v ?? selectedCourse) : null),
        DropdownButtonFormField<String>(initialValue: kind, decoration: const InputDecoration(labelText:'نوع فعالیت'), items: ['assignment','project','exam','quiz'].map((k)=>DropdownMenuItem(value:k,child:Text(kindName(k)))).toList(), onChanged: (v)=>setState(()=>kind=v ?? kind)),
        OutlinedButton.icon(onPressed: () async { final d=await pickPersianDate(context,deadline); if(d!=null && context.mounted) setState(()=>deadline=DateTime(d.year,d.month,d.day,deadline.hour,deadline.minute)); },icon:const Icon(Icons.event),label:Text('موعد: ${dateText(deadline)}')),
        OutlinedButton.icon(onPressed: () async { final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(deadline)); if(t!=null && context.mounted) setState(()=>deadline=DateTime(deadline.year,deadline.month,deadline.day,t.hour,t.minute)); },icon:const Icon(Icons.access_time),label:Text('ساعت: ${clockTime(deadline.hour*60+deadline.minute)}')),
        TextFormField(controller: details, decoration: const InputDecoration(labelText:'توضیحات'),maxLines:3),
        if(kind=='assignment') ...[const SizedBox(height:12),TextFormField(controller:checklist,decoration:const InputDecoration(labelText:'سؤال‌ها / چک‌لیست (هر خط یک مورد)'),minLines:3,maxLines:8)],
        if(kind=='project') ...[
          const SizedBox(height:12), Text('فازهای پروژه',style:Theme.of(context).textTheme.titleMedium),
          for(int i=0;i<phases.length;i++) ListTile(title:Text(phases[i].title),subtitle:Text(dateText(phases[i].deadline)),onTap:() async {final p=await _phaseEditor(context,store,phases[i]);if(p!=null && context.mounted)setState(()=>phases[i]=p);},trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>setState(()=>phases.removeAt(i)))),
          OutlinedButton.icon(onPressed:() async {final p=await _phaseEditor(context,store,null);if(p!=null && context.mounted)setState(()=>phases.add(p));},icon:const Icon(Icons.add),label:const Text('افزودن فاز')),
        ],
        if(kind=='exam' || kind=='quiz') ...[
          if(kind=='exam') DropdownButtonFormField<String>(initialValue:examType,decoration:const InputDecoration(labelText:'نوع آزمون'),items:const [DropdownMenuItem(value:'midterm',child:Text('میان‌ترم')),DropdownMenuItem(value:'final',child:Text('پایان‌ترم'))],onChanged:(v)=>setState(()=>examType=v ?? examType)),
          TextFormField(controller:room,decoration:const InputDecoration(labelText:'مکان آزمون')),
          TextFormField(controller:seat,decoration:const InputDecoration(labelText:'شماره صندلی')),
          TextFormField(controller:topics,decoration:const InputDecoration(labelText:'محدوده مطالب')),
          Text('آمادگی: $prep٪'), Slider(value:prep.toDouble(),min:0,max:100,divisions:20,onChanged:(v)=>setState(()=>prep=v.round())),
        ],
        reminderPicker(reminder,(v)=>setState(()=>reminder=v)),
        const SizedBox(height:16),
        FilledButton(onPressed:(){
          if(!formKey.currentState!.validate())return;
          final items=_mergeItems(checklist.text,existing?.items ?? []);
          final history=existing?.extensions ?? [];
          if(history.isNotEmpty && deadline!=existing!.deadline){_error(context,'برای تغییر موعد تمدیدشده از گزینه تمدید استفاده کنید.');return;}
          store.upsertTask(AcademicTask(id:existing?.id ?? store.newId(),courseId:selectedCourse,title:title.text.trim(),kind:kind,deadline:deadline,details:details.text.trim(),done:existing?.done ?? false,createdAt:existing?.createdAt ?? DateTime.now(),originalDeadline:existing?.originalDeadline,extensions:history,items:kind=='assignment'?items:[],phases:kind=='project'?phases:[],examType:examType,location:room.text.trim(),seat:seat.text.trim(),topics:topics.text.trim(),prep:prep,reminderMinutes:reminder));
          Navigator.pop(sheetContext);
        },child:const Text('ذخیره فعالیت')),
      ])),
    )),
  );
  for(final c in [title,details,checklist,room,seat,topics]) { c.dispose(); }
}
List<ChecklistItem> _mergeItems(String input,List<ChecklistItem> old) => input.split('\n').map((x)=>x.trim()).where((x)=>x.isNotEmpty).toSet().map((x)=>ChecklistItem(x,done:old.any((i)=>i.title==x && i.done))).toList();
Widget reminderPicker(int value, ValueChanged<int> onChanged) => DropdownButtonFormField<int>(initialValue:const [-1,0,5,15,30,60,1440,10080].contains(value)?value:-1,decoration:const InputDecoration(labelText:'یادآوری'),items:const [DropdownMenuItem(value:-1,child:Text('بدون یادآوری')),DropdownMenuItem(value:0,child:Text('زمان پیش‌فرض')),DropdownMenuItem(value:5,child:Text('۵ دقیقه قبل')),DropdownMenuItem(value:15,child:Text('۱۵ دقیقه قبل')),DropdownMenuItem(value:30,child:Text('۳۰ دقیقه قبل')),DropdownMenuItem(value:60,child:Text('۱ ساعت قبل')),DropdownMenuItem(value:1440,child:Text('۱ روز قبل')),DropdownMenuItem(value:10080,child:Text('۱ هفته قبل'))],onChanged:(v){if(v!=null)onChanged(v);});
Future<ProjectPhase?> _phaseEditor(BuildContext context, AppStore store, ProjectPhase? existing) async {
  final title=TextEditingController(text:existing?.title ?? '');
  final details=TextEditingController(text:existing?.details ?? '');
  final items=TextEditingController(text:existing?.items.map((x)=>x.title).join('\n') ?? '');
  var deadline=existing?.deadline ?? DateTime.now().add(const Duration(days:1));
  final result=await showEditorDialog<ProjectPhase>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:const Text('فاز پروژه'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'عنوان فاز')),TextField(controller:details,decoration:const InputDecoration(labelText:'توضیحات')),TextField(controller:items,decoration:const InputDecoration(labelText:'وظایف (هر خط یک مورد)'),minLines:3,maxLines:6),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,deadline);if(d!=null && context.mounted)setState(()=>deadline=DateTime(d.year,d.month,d.day,deadline.hour,deadline.minute));},child:Text(dateText(deadline))),OutlinedButton(onPressed:() async {final t=await showTimePicker(context:context,initialTime:TimeOfDay.fromDateTime(deadline));if(t!=null && context.mounted)setState(()=>deadline=DateTime(deadline.year,deadline.month,deadline.day,t.hour,t.minute));},child:Text(clockTime(deadline.hour*60+deadline.minute)))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text('انصراف')),FilledButton(onPressed:(){if(title.text.trim().isEmpty)return;Navigator.pop(dialog,ProjectPhase(id:existing?.id ?? store.newId(),title:title.text.trim(),deadline:deadline,details:details.text.trim(),items:_mergeItems(items.text,existing?.items ?? []),done:existing?.done ?? false));},child:const Text('ذخیره'))])));
  title.dispose();details.dispose();items.dispose();return result;
}
Future<void> extendTask(BuildContext context,AppStore store,AcademicTask task) async {
  var deadline=task.deadline.add(const Duration(days:1));
  final reason=TextEditingController();
  await showEditorDialog<void>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:const Text('تمدید مهلت'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[Text('موعد اولیه: ${dateText(task.initialDeadline)}'),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,deadline);if(d!=null && context.mounted)setState(()=>deadline=DateTime(d.year,d.month,d.day,task.deadline.hour,task.deadline.minute));},child:Text('موعد جدید: ${dateText(deadline)}')),TextField(controller:reason,decoration:const InputDecoration(labelText:'دلیل تمدید (اختیاری)'))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text('انصراف')),FilledButton(onPressed:(){if(!deadline.isAfter(task.deadline)){_error(context,'موعد جدید باید بعد از موعد فعلی باشد.');return;}store.upsertTask(task.copyWith(deadline:deadline,originalDeadline:task.initialDeadline,extensions:[...task.extensions,DeadlineExtension(deadline,reason.text.trim())]));Navigator.pop(dialog);},child:const Text('تمدید'))])));
  reason.dispose();
}

Future<void> showEventEditor(BuildContext context, AppStore store, {CampusEvent? existing, DateTime? initialDate}) async {
  final title = TextEditingController(text: existing?.title ?? '');
  final location = TextEditingController(text: existing?.location ?? '');
  final notes = TextEditingController(text: existing?.notes ?? '');
  final organizer = TextEditingController(text: existing?.organizer ?? '');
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
        Text(existing == null ? 'رویداد جدید' : 'ویرایش رویداد', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 18),
        TextFormField(controller: title, decoration: const InputDecoration(labelText: 'عنوان رویداد'), validator: _required),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: kind, decoration: const InputDecoration(labelText: 'دسته رویداد'),
          items: eventKinds.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
          onChanged: (v) => setState(() => kind = v ?? kind)),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () async {
          final picked = await pickPersianDate(context, date);
          if (picked != null && context.mounted) setState(() => date = picked);
        }, icon: const Icon(Icons.calendar_month_outlined), label: Text('تاریخ: ${dateText(date)}')),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int>(initialValue: start, isExpanded: true, decoration: const InputDecoration(labelText: 'شروع'),
            items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(), onChanged: (v) => setState(() => start = v ?? start))),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<int>(initialValue: end, isExpanded: true, decoration: const InputDecoration(labelText: 'پایان'),
            items: _timeOptions().map((m) => DropdownMenuItem(value: m, child: Text(clockTime(m)))).toList(), onChanged: (v) => setState(() => end = v ?? end))),
        ]),
        const SizedBox(height: 12),
        TextFormField(controller: location, decoration: const InputDecoration(labelText: 'مکان رویداد')),
        const SizedBox(height: 12),
        TextFormField(controller: notes, decoration: const InputDecoration(labelText: 'یادداشت'), maxLines: 3),
        TextFormField(controller: organizer, decoration: const InputDecoration(labelText: 'برگزارکننده')),
        reminderPicker(reminder, (v) => setState(() => reminder = v)),
        const SizedBox(height: 20),
        FilledButton(onPressed: () {
          if (!formKey.currentState!.validate()) return;
          if (end <= start) { _error(context, 'زمان پایان باید بعد از شروع رویداد باشد.'); return; }
          store.upsertEvent(CampusEvent(id: existing?.id ?? store.newId(), title: title.text.trim(), date: dateOnly(date), start: start, end: end,
            location: location.text.trim(), kind: kind, notes: notes.text.trim(), organizer: organizer.text.trim(), reminderMinutes: reminder));
          Navigator.pop(sheetContext);
        }, child: const Text('ذخیره رویداد')),
      ])),
    )),
  );
  title.dispose(); location.dispose(); notes.dispose(); organizer.dispose();
}

List<int> _timeOptions() => [for (int m = 360; m <= 1320; m += 30) m];
String? _required(String? value) => value == null || value.trim().isEmpty ? 'این فیلد الزامی است' : null;
void _error(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
