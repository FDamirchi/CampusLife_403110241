import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/reminders.dart';
import '../data/app_store.dart';
import '../models/entities.dart';
class RemindersPage extends StatelessWidget {
  const RemindersPage({required this.store,super.key});final AppStore store;
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_){final plans=ReminderService.plan(store);return Scaffold(appBar:AppBar(title:Text(tr('اعلان‌ها و یادآوری‌ها', "Notifications & reminders"))),body:ListView(padding:const EdgeInsets.all(16),children:[
    SwitchListTile(title:Text(tr('اعلان محلی', "Local notifications")),value:store.notificationsEnabled,onChanged:(v) async {if(v&&!await ReminderService.requestPermission()){if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('مجوز اعلان در تنظیمات گوشی لازم است.', "Enable notification permission in phone settings."))));return;}store.updateProfile(name:store.studentName,departmentName:store.department,semesterName:store.semester,notify:v);}),
    DropdownButtonFormField<int>(initialValue:const [5,15,30,60,1440,10080].contains(store.defaultReminder)?store.defaultReminder:60,decoration:InputDecoration(labelText:tr('زمان پیش‌فرض یادآوری', "Default reminder time")),items:[for(final m in [5,15,30,60,1440,10080])DropdownMenuItem(value:m,child:Text(tr('$m دقیقه قبل', "$m minutes before")))],onChanged:(v){if(v!=null)store.updateSettings(reminder:v);}),
    OutlinedButton(onPressed:() async {final ok=await ReminderService.requestPermission()&&await ReminderService.test();if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(ok?tr('اعلان آزمایشی ارسال شد.', "Test notification sent."):tr('ارسال اعلان ممکن نبود.', "Could not send notification."))));},child:Text(tr('تست اعلان دستگاه', "Test device notification"))),
    Text(tr('زمان‌بندی تقریبی است؛ اندروید ممکن است اعلان را به تأخیر بیندازد.', "Timing is approximate; Android may delay notifications.")),
    if(plans.isEmpty)ListTile(title:Text(tr('یادآوری آینده‌ای تنظیم نشده است.', "No upcoming reminders scheduled."))),
    for(final p in plans)ListTile(leading:const Icon(Icons.alarm),title:Text(p['title'] as String),subtitle:Text('${dateText(DateTime.fromMillisecondsSinceEpoch(p['at'] as int))} | ${TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(p['at'] as int)).format(context)}'))
  ]));});
}
