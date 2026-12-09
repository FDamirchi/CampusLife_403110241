import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/editors.dart';
import 'course_detail_page.dart';
class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({required this.store,super.key});
  final AppStore store;
  @override State<GlobalSearchPage> createState()=>_GlobalSearchPageState();
}
class _GlobalSearchPageState extends State<GlobalSearchPage>{
  String q='';
  String filter='all';
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:widget.store,builder:(context,_){
    bool match(String s)=>q.trim().isNotEmpty && s.toLowerCase().contains(q.trim().toLowerCase());
    final courses=widget.store.courses.where((c)=>match('${c.name} ${c.instructor} ${c.code}')).toList();
    final tasks=widget.store.tasks.where((t)=>match('${t.title} ${t.details} ${t.topics} ${t.phases.map((p)=>p.title).join(' ')}')).toList();
    final events=widget.store.events.where((e)=>match('${e.title} ${e.notes} ${e.location}')).toList();
    final options=[('all',tr('همه', "All"),courses.length+tasks.length+events.length),('course',tr('دروس', "Courses"),courses.length),('assignment',tr('تمرین‌ها', "Assignments"),tasks.where((t)=>t.kind=='assignment').length),('project',tr('پروژه‌ها', "Projects"),tasks.where((t)=>t.kind=='project').length),('exam',tr('آزمون‌ها', "Assessments"),tasks.where((t)=>t.kind=='exam'||t.kind=='quiz').length),('event',tr('رویدادها', "Events"),events.length)];
    return Scaffold(appBar:AppBar(title:Text(tr('جستجوی سراسری', "Global search"))),body:ListView(padding:const EdgeInsets.all(16),children:[
      TextField(autofocus:true,onChanged:(v)=>setState(()=>q=v),decoration:InputDecoration(prefixIcon:const Icon(Icons.search),labelText:tr('درس، فعالیت یا رویداد', "Course, activity or event"))),
      const SizedBox(height:12),
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,children:[for(final option in options) Padding(padding:const EdgeInsetsDirectional.only(end:8),child:ChoiceChip(label:Text('${option.$2} (${option.$3})'),selected:filter==option.$1,onSelected:(_)=>setState(()=>filter=option.$1)))])),
      if(q.trim().isNotEmpty && options.firstWhere((o)=>o.$1==filter).$3==0) ListTile(title:Text(tr('نتیجه‌ای یافت نشد.', "No results found."))),
      if(filter=='all'||filter=='course') for(final c in courses) ListTile(leading:const Icon(Icons.book),title:Text(c.name),subtitle:Text(c.instructor),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseDetailPage(store:widget.store,courseId:c.id)))),
      for(final t in tasks.where((t)=>filter=='all'||filter==t.kind||(filter=='exam'&&t.kind=='quiz'))) ListTile(leading:const Icon(Icons.assignment),title:Text(t.title),subtitle:Text('${kindName(t.kind)} • ${dateText(t.deadline)}'),onTap:()=>showTaskEditor(context,widget.store,existing:t)),
      if(filter=='all'||filter=='event') for(final e in events) ListTile(leading:const Icon(Icons.event),title:Text(e.title),subtitle:Text(dateText(e.date)),onTap:()=>showEventEditor(context,widget.store,existing:e)),
    ]));
  });
}
