import 'package:flutter/material.dart';
import '../core/reminders.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
class RemindersPage extends StatelessWidget {
  const RemindersPage({required this.store,super.key});final AppStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_){final plans=ReminderService.plan(store);return Scaffold(appBar:AppBar(title:const Text('اعلان‌ها و یادآوری‌ها')),body:ListView(padding:const EdgeInsets.all(16),children:[
    SwitchListTile(title:const Text('اعلان محلی'),value:store.notificationsEnabled,onChanged:(v) async {if(v&&!await ReminderService.requestPermission()){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('مجوز اعلان در تنظیمات گوشی لازم است.')));return;}store.updateProfile(name:store.studentName,departmentName:store.department,semesterName:store.semester,notify:v);}),
    DropdownButtonFormField<int>(initialValue:const [5,15,30,60,1440,10080].contains(store.defaultReminder)?store.defaultReminder:60,decoration:const InputDecoration(labelText:'زمان پیش‌فرض یادآوری'),items:[for(final m in [5,15,30,60,1440,10080])DropdownMenuItem(value:m,child:Text('$m دقیقه قبل'))],onChanged:(v){if(v!=null)store.updateSettings(reminder:v);}),
    OutlinedButton(onPressed:() async {final ok=await ReminderService.requestPermission()&&await ReminderService.test();if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(ok?'اعلان آزمایشی ارسال شد.':'ارسال اعلان ممکن نبود.')));},child:const Text('تست اعلان دستگاه')),
    const Text('زمان‌بندی تقریبی است؛ اندروید ممکن است اعلان را به تأخیر بیندازد.'),
    if(plans.isEmpty)const ListTile(title:Text('یادآوری آینده‌ای تنظیم نشده است.')),
    for(final p in plans)ListTile(leading:const Icon(Icons.alarm),title:Text(p['title'] as String),subtitle:Text('${dateText(DateTime.fromMillisecondsSinceEpoch(p['at'] as int))} | ${TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(p['at'] as int)).format(context)}'))
  ]));});
}
