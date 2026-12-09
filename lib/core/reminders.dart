import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../data/app_store.dart';
class ReminderService {
  static const _channel=MethodChannel('campuslife/reminders');
  static List<Map<String,dynamic>> plan(AppStore store) {
    if(!store.notificationsEnabled)return [];
    final result=<Map<String,dynamic>>[];
    void add(String id,String title,DateTime due,int minutes){
      if(minutes<0)return;
      final at=due.subtract(Duration(minutes:minutes==0?store.defaultReminder:minutes));
      if(at.isAfter(DateTime.now()))result.add({'id':id,'title':title,'at':at.millisecondsSinceEpoch});
    }
    for(final t in store.tasks.where((t)=>!t.done)) {
      final due=t.createdAt==null&&t.deadline.hour==0&&t.deadline.minute==0?DateTime(t.deadline.year,t.deadline.month,t.deadline.day,23,59):t.deadline;
      add('task:${t.id}',t.title,due,t.reminderMinutes);
      for(final p in t.phases.where((p)=>!p.done)) {
        add('phase:${t.id}:${p.id}',p.title,p.deadline,t.reminderMinutes);
      }
    }
    for(final e in store.events) {
      add('event:${e.id}',e.title,DateTime(e.date.year,e.date.month,e.date.day,e.start~/60,e.start%60),e.reminderMinutes);
    }
    result.sort((a,b)=>(a['at'] as int).compareTo(b['at'] as int));return result;
  }
  static Future<bool> requestPermission() async {if(kIsWeb||defaultTargetPlatform!=TargetPlatform.android)return false;try{return await _channel.invokeMethod<bool>('permission')??false;}on PlatformException{return false;}on MissingPluginException{return false;}}
  static Future<void> sync(AppStore store) async {if(kIsWeb||defaultTargetPlatform!=TargetPlatform.android)return;try{await _channel.invokeMethod<void>('sync',plan(store));}on PlatformException catch(e){debugPrint('Reminder sync: $e');}}
  static void attach(AppStore store){store.addListener(()=>sync(store));sync(store);}
  static Future<bool> test() async {try{return await _channel.invokeMethod<bool>('test')??false;}on PlatformException{return false;}on MissingPluginException{return false;}}
}
