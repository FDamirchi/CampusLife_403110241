import '../core/locale.dart';
import '../core/device_files.dart';
import '../models/entities.dart';
import 'data_management_page.dart';
import 'local_security_page.dart';
import 'package:flutter/material.dart';
import '../core/editor_routes.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../data/app_store.dart';
import '../widgets/common.dart';
import 'semester_page.dart';
import 'reminders_page.dart';
import '../core/reminders.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.store, super.key});
  final AppStore store;

  @override
  Widget build(BuildContext context) => SafeArea(child: ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
    children: [
      Text(tr('پروفایل', "Profile"), style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 18),
      ContentCard(child: Column(children: [
        CircleAvatar(radius: 39, backgroundColor: const Color(0xFFE5E4FA), child: DeviceFiles.imageBytes(store.profileImage)==null?const Icon(Icons.person, size:43,color:AppColors.indigo):ClipOval(child:Image.memory(DeviceFiles.imageBytes(store.profileImage)!,width:78,height:78,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.person,size:43,color:AppColors.indigo)))),
        const SizedBox(height: 12),
        Text(store.studentName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        if(store.studentId.isNotEmpty) Text(store.studentId, style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(store.department, style: Theme.of(context).textTheme.bodySmall),
        if(store.faculty.isNotEmpty) Text(store.faculty),
        const SizedBox(height: 16),
        OutlinedButton.icon(onPressed: () => _editProfile(context), icon: const Icon(Icons.edit_outlined), label: Text(tr('ویرایش اطلاعات', "Edit information"))),
      ])),
      const SizedBox(height: 25),
      SectionTitle(tr('اطلاعات تحصیلی', "Academic information")),
      ContentCard(child: Column(children: [
        _DetailRow(icon: Icons.badge_outlined, label: tr('شماره دانشجویی', "Student ID"), value: store.studentId.isEmpty ? '—' : store.studentId),
        const Divider(),
        _DetailRow(icon: Icons.school_outlined, label: tr('رشته تحصیلی', "Major"), value: store.department),
        const Divider(),
        _DetailRow(icon: Icons.calendar_today_outlined, label: tr('نیمسال', "Semester"), value: store.semester),
        const Divider(),
        _DetailRow(icon: Icons.book_outlined, label: tr('درس‌های فعال', "Active courses"), value: '${store.courses.length}'),
        const Divider(),
        _DetailRow(icon: Icons.credit_score_outlined, label: tr('مجموع واحدها', "Total credits"), value: '${store.totalUnits}'),
        const Divider(),
        _DetailRow(icon:Icons.calculate_outlined,label:tr('معدل واحدهای نمره‌دار', "GPA for graded credits"),value:store.gpa?.toStringAsFixed(2) ?? '—'),
      ])),
      const SizedBox(height: 25),
      ContentCard(child: ListTile(leading:const Icon(Icons.calendar_month),title:Text(tr('مدیریت ترم‌ها', "Manage semesters")),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SemesterPage(store:store))))),
      const SizedBox(height:25),
      SectionTitle(tr('پشتیبان‌گیری از داده‌ها', "Data backup")),
      ContentCard(child:ListTile(leading:const Icon(Icons.storage),title:Text(tr('مدیریت داده‌ها','Data management')),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>DataManagementPage(store:store))))),
      const SizedBox(height: 25),
      SectionTitle(tr('تنظیمات', "Settings")),
      ContentCard(child: Column(children: [
        SwitchListTile(contentPadding: EdgeInsets.zero, secondary: const Icon(Icons.notifications_outlined),
          title: Text(tr('اعلان‌های محلی', "Local notifications")),
          subtitle: Text(tr('برای فعالیت‌های دارای یادآوری؛ نیازمند مجوز اعلان دستگاه.', "For activities with reminders; requires device permission.")),
          value: store.notificationsEnabled,
          onChanged: (value) async {
            if(value && !await ReminderService.requestPermission()) { if(context.mounted) _message(context,tr('مجوز اعلان را در تنظیمات گوشی فعال کنید.', "Enable notification permission in phone settings.")); return; }
            store.updateProfile(name:store.studentName,departmentName:store.department,semesterName:store.semester,notify:value);
          }),
        ListTile(leading:const Icon(Icons.notifications_active_outlined),title:Text(tr('تنظیم و مشاهده یادآوری‌ها', "Manage reminders")),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RemindersPage(store:store)))),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(key:ValueKey('theme-${store.darkMode}-${store.followSystemTheme}'),initialValue:store.followSystemTheme?'system':store.darkMode?'dark':'light',decoration:InputDecoration(labelText:tr('پوسته ظاهری','Appearance')),items:[DropdownMenuItem(value:'light',child:Text(tr('روشن','Light'))),DropdownMenuItem(value:'dark',child:Text(tr('تاریک','Dark'))),DropdownMenuItem(value:'system',child:Text(tr('سیستم','System')))],onChanged:(v){if(v=='system'){store.updateSettings(systemTheme:true);}else if(v!=null){store.updateSettings(dark:v=='dark');}}),
        const SizedBox(height:12),
        DropdownButtonFormField<String>(key:ValueKey(store.language),initialValue:store.language,decoration:InputDecoration(labelText:tr('زبان و تقویم','Language & calendar')),items:const [DropdownMenuItem(value:'fa',child:Text('فارسی • شمسی')),DropdownMenuItem(value:'en',child:Text('English • Gregorian'))],onChanged:(v){if(v!=null)store.updateSettings(locale:v);}),
        const SizedBox(height:12),
        DropdownButtonFormField<int>(key:ValueKey(store.weekStart),initialValue:store.weekStart,decoration:InputDecoration(labelText:tr('روز آغاز هفته','First day of week')),items:[for(int i=0;i<7;i++)DropdownMenuItem(value:i,child:Text(dayNames[i]))],onChanged:(v){if(v!=null)store.updateSettings(firstDay:v);}),
        const Divider(),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.restart_alt),
          title: Text(tr('بازنشانی داده‌های نمونه', "Reset sample data")),
          subtitle: Text(tr('تغییرات فعلی حذف می‌شوند.', "Current changes will be removed.")),
          onTap: () async {
            if (await confirmDelete(context, tr('تمام اطلاعات فعلی', "All current data")) && context.mounted) {
              store.resetExamples();
              _message(context, tr('داده‌های نمونه بازیابی شدند.', "Sample data restored."));
            }
          }),
      ])),
      const SizedBox(height:24),
      SectionTitle(tr('امنیت و ورود','Security & access')),
      const ContentCard(child:LocalSecuritySettings()),
      const SizedBox(height:24),
      Center(child: Text(tr('CampusLife • نسخه 1.0.0 • 403110241', "CampusLife • Version 1.0.0 • 403110241"), style: Theme.of(context).textTheme.bodySmall)),
    ],
  ));

  Future<void> _editProfile(BuildContext context) async {
    final name = TextEditingController(text: store.studentName);
    final dept = TextEditingController(text: store.department);
    final faculty = TextEditingController(text:store.faculty);
    final semester = TextEditingController(text: store.semester);
    final studentId = TextEditingController(text:store.studentId);
    String profileImage = store.profileImage;
    final form = GlobalKey<FormState>();
    await showEditorDialog<void>(context: context, builder: (dialog) => StatefulBuilder(builder:(context,setState)=>AlertDialog(
      title: Text(tr('ویرایش پروفایل', "Edit profile")),
      content: SizedBox(width: 380, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: name, decoration: InputDecoration(labelText: tr('نام و نام خانوادگی', "Full name")),
          validator: (v) => v == null || v.trim().isEmpty ? tr('نام را وارد کنید', "Enter your name") : null),
        const SizedBox(height: 12),
        TextFormField(controller: dept, decoration: InputDecoration(labelText: tr('رشته تحصیلی', "Major"))),
        TextFormField(controller:faculty,decoration:InputDecoration(labelText:tr('دانشکده', "Faculty"))),
        const SizedBox(height: 12),
        TextFormField(controller: semester, decoration: InputDecoration(labelText: tr('نیمسال', "Semester"))),
        const SizedBox(height:12),
        TextFormField(controller:studentId,decoration:InputDecoration(labelText:tr('شماره دانشجویی (اختیاری)','Student ID (optional)'))),
        if(DeviceFiles.imageBytes(profileImage)!=null) ...[const SizedBox(height:8),Image.memory(DeviceFiles.imageBytes(profileImage)!,height:80,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image)),TextButton(onPressed:()=>setState(()=>profileImage=''),child:Text(tr('حذف تصویر','Remove image')))],
        OutlinedButton.icon(onPressed:() async {try{final picked=await DeviceFiles.pickImage();if(picked!=null&&context.mounted)setState(()=>profileImage=picked);}on PlatformException{if(context.mounted)_message(context,tr('انتخاب تصویر ممکن نبود.','Could not select image.'));}on MissingPluginException{if(context.mounted)_message(context,tr('انتخاب تصویر در دسترس نیست.','Image picker unavailable.'));}},icon:const Icon(Icons.image_outlined),label:Text(tr('انتخاب تصویر پروفایل','Choose profile image'))),
      ])))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: Text(tr('انصراف', "Cancel"))),
        FilledButton(onPressed: () {
          if (!form.currentState!.validate()) return;
          store.updateProfile(name: name.text, departmentName: dept.text, semesterName: semester.text,
            notify: store.notificationsEnabled);
          store.updateSettings(facultyName:faculty.text.trim(),studentNumber:studentId.text.trim(),image:profileImage);
          Navigator.pop(dialog);
        }, child: Text(tr('ذخیره', "Save"))),
      ],
    )));
    name.dispose(); dept.dispose(); semester.dispose(); faculty.dispose(); studentId.dispose();
  }

  void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, color: AppColors.indigo),
    const SizedBox(width: 12),
    Expanded(child: Text(label)),
    Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.end)),
  ]);
}
