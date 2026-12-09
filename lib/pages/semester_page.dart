import 'package:flutter/material.dart';
import '../core/editor_routes.dart';
import '../core/persian_dates.dart';
import '../models/entities.dart';
import '../data/app_store.dart';
class SemesterPage extends StatelessWidget {
  const SemesterPage({required this.store,super.key});
  final AppStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_)=>Scaffold(appBar:AppBar(title:const Text('مدیریت ترم')),body:ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:ListTile(title:Text(store.semester),subtitle:Text('ترم فعال | ${store.totalUnits} واحد\n${store.termStart==null?'تاریخ شروع تعیین نشده':dateText(store.termStart!)} تا ${store.termEnd==null?'تاریخ پایان تعیین نشده':dateText(store.termEnd!)}'),trailing:IconButton(icon:const Icon(Icons.edit),onPressed:()=>_termDialog(context,false)))),
    FilledButton(onPressed:()=>_termDialog(context,true),child:const Text('آرشیو ترم و شروع ترم جدید')),
    const SizedBox(height:20),const Text('ترم‌های پیشین'),
    if(store.archivedTerms.isEmpty) const Text('هنوز ترمی آرشیو نشده است.'),
    for(final a in store.archivedTerms.reversed) Card(child:ListTile(title:Text(a['name'] as String),subtitle:Text('${(a['courses'] as List).length} درس | ${(a['tasks'] as List).length} فعالیت | معدل: ${(a['gpa'] as num?)?.toStringAsFixed(2) ?? '—'}'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>_ArchivePage(data:a)))))
  ])));
  Future<void> _termDialog(BuildContext context,bool archive) async {
    final name=TextEditingController(text:archive?'':store.semester);
    var start=archive?DateTime.now():store.termStart??DateTime.now(); var end=archive?start.add(const Duration(days:120)):store.termEnd??start.add(const Duration(days:120));
    await showEditorDialog<void>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(title:Text(archive?'ترم جدید':'تاریخ‌های ترم'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[if(archive) const Text('درس‌ها و فعالیت‌های فعلی در آرشیو باقی می‌مانند؛ ترم جدید خالی خواهد بود. رویدادهای مستقل حفظ می‌شوند.'),if(archive) TextField(controller:name,decoration:const InputDecoration(labelText:'نام ترم جدید')),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,start);if(d!=null && context.mounted)setState(()=>start=d);},child:Text('شروع: ${dateText(start)}')),OutlinedButton(onPressed:() async {final d=await pickPersianDate(context,end);if(d!=null && context.mounted)setState(()=>end=d);},child:Text('پایان: ${dateText(end)}'))])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:const Text('انصراف')),FilledButton(onPressed:(){if(end.isBefore(start)||(archive&&name.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('نام و تاریخ‌ها را بررسی کنید.')));return;}if(archive){store.archiveAndStart(name.text,start,end);}else{store.updateTermDates(start,end);}Navigator.pop(dialog);},child:Text(archive?'آرشیو و شروع':'ذخیره'))])));name.dispose();
  }
}
class _ArchivePage extends StatelessWidget {
  const _ArchivePage({required this.data}); final Map<String,dynamic> data;
  @override Widget build(BuildContext context){final courses=(data['courses'] as List).map((x)=>Course.fromJson(Map<String,dynamic>.from(x as Map)));final tasks=(data['tasks'] as List).map((x)=>AcademicTask.fromJson(Map<String,dynamic>.from(x as Map))).toList();return Scaffold(appBar:AppBar(title:Text(data['name'] as String)),body:ListView(children:[for(final c in courses) ExpansionTile(title:Text(c.name),subtitle:Text('${c.units} واحد | ${c.instructor}'),children:[for(final t in tasks.where((t)=>t.courseId==c.id)) ListTile(title:Text(t.title),subtitle:Text('${kindName(t.kind)} | ${dateText(t.deadline)}'),trailing:Icon(t.done?Icons.check_circle:Icons.pending_outlined))]) ]));}
}
