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
      Text('پروفایل', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 18),
      ContentCard(child: Column(children: [
        const CircleAvatar(radius: 39, backgroundColor: Color(0xFFE5E4FA), child: Icon(Icons.person, size: 43, color: AppColors.indigo)),
        const SizedBox(height: 12),
        Text(store.studentName, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        const Text('۴۰۳۱۱۰۲۴۱', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(store.department, style: Theme.of(context).textTheme.bodySmall),
        if(store.faculty.isNotEmpty) Text(store.faculty),
        const SizedBox(height: 16),
        OutlinedButton.icon(onPressed: () => _editProfile(context), icon: const Icon(Icons.edit_outlined), label: const Text('ویرایش اطلاعات')),
      ])),
      const SizedBox(height: 25),
      const SectionTitle('اطلاعات تحصیلی'),
      ContentCard(child: Column(children: [
        const _DetailRow(icon: Icons.badge_outlined, label: 'شماره دانشجویی', value: '403110241'),
        const Divider(),
        _DetailRow(icon: Icons.school_outlined, label: 'رشته تحصیلی', value: store.department),
        const Divider(),
        _DetailRow(icon: Icons.calendar_today_outlined, label: 'نیمسال', value: store.semester),
        const Divider(),
        _DetailRow(icon: Icons.book_outlined, label: 'درس‌های فعال', value: '${store.courses.length}'),
        const Divider(),
        _DetailRow(icon: Icons.credit_score_outlined, label: 'مجموع واحدها', value: '${store.totalUnits}'),
        const Divider(),
        _DetailRow(icon:Icons.calculate_outlined,label:'معدل واحدهای نمره‌دار',value:store.gpa?.toStringAsFixed(2) ?? '—'),
      ])),
      const SizedBox(height: 25),
      ContentCard(child: ListTile(leading:const Icon(Icons.calendar_month),title:const Text('مدیریت ترم‌ها'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SemesterPage(store:store))))),
      const SizedBox(height:25),
      const SectionTitle('پشتیبان‌گیری از داده‌ها'),
      ContentCard(child: Column(children: [
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.copy_all_outlined),
          title: const Text('کپی فایل پشتیبان'),
          subtitle: const Text('درس‌ها، فعالیت‌ها، رویدادها و اطلاعات دانشجو'),
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: store.exportJson()));
            if (context.mounted) _message(context, 'نسخه پشتیبان JSON در کلیپ‌بورد کپی شد.');
          }),
        const Divider(),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.settings_backup_restore),
          title: const Text('بازیابی اطلاعات'),
          subtitle: const Text('جایگزینی اطلاعات با متن پشتیبان JSON'),
          onTap: () => _importBackup(context)),
      ])),
      const SizedBox(height: 25),
      const SectionTitle('تنظیمات'),
      ContentCard(child: Column(children: [
        SwitchListTile(contentPadding: EdgeInsets.zero, secondary: const Icon(Icons.notifications_outlined),
          title: const Text('اعلان‌های محلی'),
          subtitle: const Text('برای فعالیت‌های دارای یادآوری؛ نیازمند مجوز اعلان دستگاه.'),
          value: store.notificationsEnabled,
          onChanged: (value) async {
            if(value && !await ReminderService.requestPermission()) { if(context.mounted) _message(context,'مجوز اعلان را در تنظیمات گوشی فعال کنید.'); return; }
            store.updateProfile(name:store.studentName,departmentName:store.department,semesterName:store.semester,notify:value);
          }),
        ListTile(leading:const Icon(Icons.notifications_active_outlined),title:const Text('تنظیم و مشاهده یادآوری‌ها'),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RemindersPage(store:store)))),
        SwitchListTile(title:const Text('تم تاریک'),value:store.darkMode,onChanged:(v)=>store.updateSettings(dark:v)),
        const Divider(),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.restart_alt),
          title: const Text('بازنشانی داده‌های نمونه'),
          subtitle: const Text('تغییرات فعلی حذف می‌شوند.'),
          onTap: () async {
            if (await confirmDelete(context, 'تمام اطلاعات فعلی') && context.mounted) {
              store.resetExamples();
              _message(context, 'داده‌های نمونه بازیابی شدند.');
            }
          }),
      ])),
      const SizedBox(height: 24),
      Center(child: Text('CampusLife • نسخه 1.0.0 • 403110241', style: Theme.of(context).textTheme.bodySmall)),
    ],
  ));

  Future<void> _editProfile(BuildContext context) async {
    final name = TextEditingController(text: store.studentName);
    final dept = TextEditingController(text: store.department);
    final faculty = TextEditingController(text:store.faculty);
    final semester = TextEditingController(text: store.semester);
    final form = GlobalKey<FormState>();
    await showEditorDialog<void>(context: context, builder: (dialog) => AlertDialog(
      title: const Text('ویرایش پروفایل'),
      content: SizedBox(width: 380, child: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'نام و نام خانوادگی'),
          validator: (v) => v == null || v.trim().isEmpty ? 'نام را وارد کنید' : null),
        const SizedBox(height: 12),
        TextFormField(controller: dept, decoration: const InputDecoration(labelText: 'رشته تحصیلی')),
        TextFormField(controller:faculty,decoration:const InputDecoration(labelText:'دانشکده')),
        const SizedBox(height: 12),
        TextFormField(controller: semester, decoration: const InputDecoration(labelText: 'نیمسال')),
      ])))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('انصراف')),
        FilledButton(onPressed: () {
          if (!form.currentState!.validate()) return;
          store.updateProfile(name: name.text, departmentName: dept.text, semesterName: semester.text,
            notify: store.notificationsEnabled);
          store.updateSettings(facultyName:faculty.text.trim());
          Navigator.pop(dialog);
        }, child: const Text('ذخیره')),
      ],
    ));
    name.dispose(); dept.dispose(); semester.dispose(); faculty.dispose();
  }

  Future<void> _importBackup(BuildContext context) async {
    final input = TextEditingController();
    final clipboard = await Clipboard.getData('text/plain');
    if (!context.mounted) { input.dispose(); return; }
    input.text = clipboard?.text ?? '';
    await showEditorDialog<void>(context: context, builder: (dialog) => AlertDialog(
      title: const Text('بازیابی نسخه پشتیبان'),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('متن JSON را جای‌گذاری کنید. همه داده‌های فعلی با اطلاعات پشتیبان جایگزین می‌شوند.'),
        const SizedBox(height: 12),
        TextField(controller: input, minLines: 4, maxLines: 9, textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'محتوای پشتیبان JSON')),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('انصراف')),
        FilledButton(onPressed: () async {
          try {
            await store.importJson(input.text);
            if (!dialog.mounted) return;
            Navigator.pop(dialog);
            if (context.mounted) _message(context, 'اطلاعات با موفقیت بازیابی شد.');
          } on FormatException catch (e) {
            if (dialog.mounted) _message(dialog, e.message);
          }
        }, child: const Text('بازیابی')),
      ],
    ));
    input.dispose();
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
    Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.left)),
  ]);
}
