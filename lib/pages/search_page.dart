import 'package:flutter/material.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
import '../widgets/editors.dart';
import 'course_detail_page.dart';
class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({required this.store,super.key});final AppStore store;
  @override State<GlobalSearchPage> createState()=>_GlobalSearchPageState();
}
class _GlobalSearchPageState extends State<GlobalSearchPage>{String q='';
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:widget.store,builder:(context,_){bool match(String s)=>s.toLowerCase().contains(q.trim().toLowerCase());return Scaffold(appBar:AppBar(title:const Text('جستجوی سراسری')),body:ListView(padding:const EdgeInsets.all(16),children:[TextField(autofocus:true,onChanged:(v)=>setState(()=>q=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),labelText:'درس، فعالیت یا رویداد')),
    if(q.trim().isNotEmpty)...[for(final c in widget.store.courses.where((c)=>match('${c.name} ${c.instructor} ${c.code}'))) ListTile(leading:const Icon(Icons.book),title:Text(c.name),subtitle:Text(c.instructor),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CourseDetailPage(store:widget.store,courseId:c.id)))),for(final t in widget.store.tasks.where((t)=>match('${t.title} ${t.details} ${t.topics}'))) ListTile(leading:const Icon(Icons.assignment),title:Text(t.title),subtitle:Text(kindName(t.kind)),onTap:()=>showTaskEditor(context,widget.store,existing:t)),for(final e in widget.store.events.where((e)=>match('${e.title} ${e.notes} ${e.location}'))) ListTile(leading:const Icon(Icons.event),title:Text(e.title),subtitle:Text(dateText(e.date)),onTap:()=>showEventEditor(context,widget.store,existing:e))]
  ]));});
}
