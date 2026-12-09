import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/local_security.dart';
import '../core/locale.dart';
import '../data/app_store.dart';
import 'app_shell.dart';
import 'local_security_page.dart';

class StartupPage extends StatefulWidget {
  const StartupPage({required this.store,super.key});
  final AppStore store;
  @override State<StartupPage> createState()=>_StartupPageState();
}
class _StartupPageState extends State<StartupPage>{
  bool loading=true,locked=false,biometric=false,failed=false;
  int step=0;
  @override void initState(){super.initState();_load();}
  Future<void> _load() async {
    try {
      final lock=await LocalSecurity.locked();
      final status=await LocalSecurity.status();
      if(!mounted)return;
      setState((){locked=lock;biometric=status['bio']==true&&status['available']==true;loading=false;failed=false;});
    } on PlatformException { if(mounted)setState((){loading=false;failed=true;}); }
  }
  void _finish(){widget.store.updateSettings(setupDone:true);setState((){});}
  @override Widget build(BuildContext context){
    final store=widget.store;
    if(loading||failed)return Scaffold(body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Image.asset('assets/CampusLife_Logo.png',width:116,height:116),const SizedBox(height:24),Text(tr('کمپس‌لایف','CampusLife'),style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:12),if(loading)...[const CircularProgressIndicator(),Text(tr('در حال بارگذاری...','Loading...'))]else OutlinedButton(onPressed:(){setState(()=>loading=true);_load();},child:Text(tr('تلاش مجدد','Try again')))])));
    if(locked)return LocalLockPage(onUnlock:()=>setState(()=>locked=false),allowBiometric:biometric);
    if(store.onboardingDone)return AppShell(store:store);
    return Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(28),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:450),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisSize:MainAxisSize.min,children:[
      if(step==0)...[Center(child:Image.asset('assets/CampusLife_Logo.png',width:132,height:132)),const SizedBox(height:24),Text(tr('کمپس‌لایف','CampusLife'),textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),Text(tr('مدیریت آفلاین زندگی دانشگاهی','Offline academic life management'),textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:16),Text(tr('کلاس‌ها، تکالیف، پروژه‌ها و امتحانات خود را بدون نیاز به اینترنت مدیریت کنید.','Manage classes, assignments, projects and exams without internet.'),textAlign:TextAlign.center),const SizedBox(height:28),FilledButton(onPressed:()=>setState(()=>step=1),child:Text(tr('شروع','Get started'))),TextButton(onPressed:_finish,child:Text(tr('ورود بدون تنظیمات','Continue without setup')))]else...[
        Text(tr('زبان و پوسته','Language & appearance'),style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:12),Text(tr('زبان و ظاهر برنامه را انتخاب کنید.','Choose the language and appearance.')),const SizedBox(height:20),
        DropdownButtonFormField<String>(key:ValueKey(store.language),initialValue:store.language,decoration:InputDecoration(labelText:tr('زبان','Language')),items:const [DropdownMenuItem(value:'fa',child:Text('فارسی • شمسی')),DropdownMenuItem(value:'en',child:Text('English • Gregorian'))],onChanged:(v){if(v!=null){store.updateSettings(locale:v);setState((){});}}),const SizedBox(height:16),
        DropdownButtonFormField<String>(initialValue:store.followSystemTheme?'system':store.darkMode?'dark':'light',decoration:InputDecoration(labelText:tr('پوسته','Theme')),items:[DropdownMenuItem(value:'light',child:Text(tr('روشن','Light'))),DropdownMenuItem(value:'dark',child:Text(tr('تاریک','Dark'))),DropdownMenuItem(value:'system',child:Text(tr('سیستم','System')))],onChanged:(v){if(v=='system'){store.updateSettings(systemTheme:true);}else if(v!=null){store.updateSettings(dark:v=='dark');}setState((){});}),const SizedBox(height:28),FilledButton(onPressed:_finish,child:Text(tr('شروع استفاده','Start using CampusLife'))),TextButton(onPressed:()=>setState(()=>step=0),child:Text(tr('بازگشت','Back'))),
      ],
    ]))))));
  }
}
