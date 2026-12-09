import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/editor_routes.dart';
import '../core/persian_dates.dart';
import '../models/entities.dart';
import '../data/app_store.dart';
class SemesterPage extends StatelessWidget {
  const SemesterPage({required this.store,super.key});
  final AppStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_)=>Scaffold(appBar:AppBar(title:Text(tr('مدیریت ترم', "Semester management"))),body:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(title:Text(store.semester),subtitle:Text(tr('ترم فعال | ${store.totalUnits} واحد\n${store.termStart==null?'تاریخ شروع تعیین نشده':dateText(store.termStart!)} تا ${store.termEnd==null?'تاریخ پایان تعیین نشده':dateText(store.termEnd!)}', "Active semester | ${store.totalUnits} credits\n${store.termStart==null?'Start date not set':dateText(store.termStart!)} to ${store.termEnd==null?'End date not set':dateText(store.termEnd!)}")),trailing:IconButton(icon:const Icon(Icons.edit),onPressed:()=>_termDialog(context,false)))),
    FilledButton(onPressed:()=>_termDialog(context,true),child:Text(tr('آرشیو ترم و شروع ترم جدید', "Archive semester and start a new one"))),
    const SizedBox(height:20),Text(tr('ترم‌های پیشین', "Previous semesters")),
    if(store.archivedTerms.isEmpty) Text(tr('هنوز ترمی آرشیو نشده است.', "No archived semesters yet.")),
    for(final a in store.archivedTerms.reversed) Card(child:ListTile(title:Text(a['name'] as String),subtitle:Text(tr('${(a['courses'] as List).length} درس | ${(a['tasks'] as List).length} فعالیت | معدل: ${(a['gpa'] as num?)?.toStringAsFixed(2) ?? '—'}', "${(a['courses'] as List).length} courses | ${(a['tasks'] as List).length} activities | GPA: ${(a['gpa'] as num?)?.toStringAsFixed(2) ?? '—'}")),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>_ArchivePage(data:a)))))
  ])));
  Future<void> _termDialog(BuildContext context,bool archive) async {
    final name=TextEditingController(text:archive?'':store.semester);
    var start=archive?DateTime.now():store.termStart??DateTime.now(); var end=archive?start.add(const Duration(days:120)):store.termEnd??start.add(const Duration(days:120));
    await showEditorDialog<void>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:Text(archive?tr('ترم جدید', "New semester"):tr('تاریخ‌های ترم', "Semester dates")),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[if(archive) Text(tr('درس‌ها و فعالیت‌های فعلی در آرشیو باقی می‌مانند؛ ترم جدید خالی خواهد بود. رویدادهای مستقل حفظ می‌شوند.', "Current courses and activities will remain in the archive; the new term will be empty. Independent events are preserved.")),if(archive) TextField(controller:name,decoration:InputDecoration(labelText:tr('نام ترم جدید', "New semester name"))),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,start);if(d!=null && context.mounted)setState(()=>start=d);},child:Text(tr('شروع: ${dateText(start)}', "Start: ${dateText(start)}"))),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,end);if(d!=null && context.mounted)setState(()=>end=d);},child:Text(tr('پایان: ${dateText(end)}', "End: ${dateText(end)}")))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:Text(tr('انصراف', "Cancel"))),FilledButton(onPressed:(){if(end.isBefore(start)||(archive&&name.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('نام و تاریخ‌ها را بررسی کنید.', "Check the name and dates."))));return;}if(archive){store.archiveAndStart(name.text,start,end);}else{store.updateTermDates(start,end);}Navigator.pop(dialog);},child:Text(archive?tr('آرشیو و شروع', "Archive and start"):tr('ذخیره', "Save")))])));name.dispose();
  }
}
class _ArchivePage extends StatelessWidget {
  const _ArchivePage({required this.data}); final Map<String,dynamic> data;
  @override Widget build(BuildContext context){final courses=(data['courses'] as List).map((x)=>Course.fromJson(Map<String,dynamic>.from(x as Map)));final tasks=(data['tasks'] as List).map((x)=>AcademicTask.fromJson(Map<String,dynamic>.from(x as Map))).toList();return Scaffold(appBar:AppBar(title:Text(data['name'] as String)),body:ListView(children:[for(final c in courses) ExpansionTile(title:Text(c.name),subtitle:Text(tr('${c.units} واحد | ${c.instructor}', "${c.units} credits | ${c.instructor}")),children:[for(final t in tasks.where((t)=>t.courseId==c.id)) ListTile(title:Text(t.title),subtitle:Text('${kindName(t.kind)} | ${dateText(t.deadline)}'),trailing:Icon(t.done?Icons.check_circle:Icons.pending_outlined))]) ]));}
}
