import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/device_files.dart';
import '../core/locale.dart';
import '../data/app_store.dart';
import '../widgets/common.dart';

class DataManagementPage extends StatelessWidget {
  const DataManagementPage({required this.store,super.key});
  final AppStore store;
  void _message(BuildContext context,String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  Future<void> _export(BuildContext context) async {
    try {
      final ok=await DeviceFiles.exportJson(store.exportJson());
      if(ok && context.mounted) _message(context,tr('فایل پشتیبان ذخیره شد.','Backup file saved.'));
    } on PlatformException { if(context.mounted) _message(context,tr('ذخیره فایل ممکن نبود.','Could not save file.')); }
    on MissingPluginException { if(context.mounted) _message(context,tr('انتخابگر فایل در دسترس نیست.','File picker unavailable.')); }
  }
  Future<void> _restore(BuildContext context) async {
    try {
      final text=await DeviceFiles.importJson();
      if(text==null || !context.mounted) return;
      final ok=await showDialog<bool>(context:context,builder:(dialog)=>AlertDialog(title:Text(tr('بازیابی اطلاعات','Restore data')),content:Text(tr('داده‌های فعلی با محتوای فایل جایگزین می‌شوند. ادامه می‌دهید؟','Current data will be replaced with this backup. Continue?')),actions:[TextButton(onPressed:()=>Navigator.pop(dialog,false),child:Text(tr('انصراف','Cancel'))),FilledButton(onPressed:()=>Navigator.pop(dialog,true),child:Text(tr('بازیابی','Restore')))]));
      if(ok!=true || !context.mounted) return;
      await store.importJson(text);
      if(context.mounted) _message(context,tr('اطلاعات بازیابی شد.','Data restored.'));
    } on FormatException catch(e) { if(context.mounted) _message(context,e.message); }
    on PlatformException { if(context.mounted) _message(context,tr('خواندن فایل ممکن نبود.','Could not read file.')); }
    on MissingPluginException { if(context.mounted) _message(context,tr('انتخابگر فایل در دسترس نیست.','File picker unavailable.')); }
  }
  @override Widget build(BuildContext context)=>AnimatedBuilder(animation:store,builder:(context,_)=>Scaffold(appBar:AppBar(title:Text(tr('مدیریت داده‌ها','Data management'))),body:ListView(padding:const EdgeInsets.all(20),children:[
    ContentCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('حریم خصوصی محلی','Local privacy'),style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:8),Text(tr('تمام داده‌ها روی گوشی شما ذخیره می‌شوند.','All data is stored on your phone.'))])),
    const SizedBox(height:16),
    SectionTitle(tr('وضعیت حافظه محلی','Local storage')),
    ContentCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('حجم داده: ${(utf8.encode(store.exportJson()).length/1024).toStringAsFixed(1)} کیلوبایت','Data size: ${(utf8.encode(store.exportJson()).length/1024).toStringAsFixed(1)} KB')),Text(tr('${store.courses.length} درس • ${store.tasks.length} فعالیت • ${store.events.length} رویداد','${store.courses.length} courses • ${store.tasks.length} activities • ${store.events.length} events'))])),
    const SizedBox(height:24),
    FilledButton.icon(onPressed:()=>_export(context),icon:const Icon(Icons.file_download_outlined),label:Text(tr('دریافت فایل JSON','Export JSON file'))),
    const SizedBox(height:12),
    OutlinedButton.icon(onPressed:()=>_restore(context),icon:const Icon(Icons.file_upload_outlined),label:Text(tr('انتخاب فایل JSON و بازیابی','Select JSON file and restore'))),
  ])));
}
