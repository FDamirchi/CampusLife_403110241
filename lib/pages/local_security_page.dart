import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/editor_routes.dart';
import '../core/local_security.dart';
import '../core/locale.dart';

class LocalSecuritySettings extends StatefulWidget {
  const LocalSecuritySettings({super.key});
  @override State<LocalSecuritySettings> createState()=>_LocalSecuritySettingsState();
}
class _LocalSecuritySettingsState extends State<LocalSecuritySettings> {
  Map<String,bool> status={};
  bool loaded=false;
  @override void initState(){super.initState();_refresh();}
  Future<void> _refresh() async {
    try {final value=await LocalSecurity.status();if(mounted)setState((){status=value;loaded=true;});}
    on PlatformException {if(mounted)setState(()=>loaded=true);}
  }
  void _message(String value){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
  Future<void> _pinDialog({bool disable=false}) async {
    final current=TextEditingController();final next=TextEditingController();final confirm=TextEditingController();
    final existing=status['pin']==true;
    await showEditorDialog<void>(context:context,builder:(dialog)=>StatefulBuilder(builder:(context,setState)=>AlertDialog(
      title:Text(disable?tr('غیرفعال کردن پین','Disable PIN'):existing?tr('تغییر پین','Change PIN'):tr('فعال کردن پین','Enable PIN')),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        if(existing) _pinField(current,tr('پین فعلی','Current PIN')),
        if(!disable)...[_pinField(next,tr('پین ۴ رقمی جدید','New 4-digit PIN')),_pinField(confirm,tr('تکرار پین','Confirm PIN'))],
        Text(tr('پین برای قفل محلی برنامه است؛ آن را فراموش نکنید.','This PIN locks the app locally. Do not forget it.')),
      ])),actions:[TextButton(onPressed:()=>Navigator.pop(dialog),child:Text(tr('انصراف','Cancel'))),FilledButton(onPressed:() async {
        if(!disable&&(next.text.length!=4||next.text!=confirm.text)){_message(tr('دو پین چهار رقمی یکسان وارد کنید.','Enter two matching four-digit PINs.'));return;}
        final ok=await LocalSecurity.action(disable?'disablePin':'setPin',disable?current.text:{'pin':next.text,'current':current.text});
        if(!dialog.mounted)return;
        if(ok){Navigator.pop(dialog);await _refresh();}else{_message(tr('پین نامعتبر است؛ پس از چند تلاش کمی صبر کنید.','Incorrect PIN; wait briefly after repeated attempts.'));}
      },child:Text(tr('تأیید','Confirm')))])));
    current.dispose();next.dispose();confirm.dispose();
  }
  Widget _pinField(TextEditingController controller,String label)=>TextField(controller:controller,obscureText:true,keyboardType:TextInputType.number,maxLength:4,inputFormatters:[FilteringTextInputFormatter.digitsOnly],decoration:InputDecoration(labelText:label));
  @override Widget build(BuildContext context){
    if(!loaded)return const Center(child:Padding(padding:EdgeInsets.all(8),child:CircularProgressIndicator()));
    final pin=status['pin']==true;
    return Column(children:[
      SwitchListTile(secondary:const Icon(Icons.lock_outline),title:Text(tr('ورود با پین','PIN unlock')),value:pin,onChanged:status.isEmpty?null:(v)=>_pinDialog(disable:!v)),
      if(pin)TextButton(onPressed:()=>_pinDialog(),child:Text(tr('تغییر پین','Change PIN'))),
      SwitchListTile(secondary:const Icon(Icons.fingerprint),title:Text(tr('ورود با اثر انگشت','Biometric unlock')),subtitle:Text(!pin?tr('ابتدا پین را فعال کنید.','Enable a PIN first.'):status['available']!=true?tr('احراز هویت بیومتریک در دستگاه فعال نیست.','Biometrics are not enrolled or available.'):tr('با احراز هویت دستگاه وارد شوید.','Use device biometrics to unlock.')),value:status['bio']==true,onChanged:pin&&(status['available']==true||status['bio']==true)?(v)async{final ok=v?await LocalSecurity.biometric(enable:true):await LocalSecurity.action('disableBio');if(!ok)_message(tr('عملیات انجام نشد.','Operation was not completed.'));await _refresh();}:null),
    ]);
  }
}

class LocalLockPage extends StatefulWidget {
  const LocalLockPage({required this.onUnlock,required this.allowBiometric,super.key});
  final VoidCallback onUnlock;
  final bool allowBiometric;
  @override State<LocalLockPage> createState()=>_LocalLockPageState();
}
class _LocalLockPageState extends State<LocalLockPage>{
  String pin='';bool busy=false;String? error;
  Future<void> _verify() async {
    if(busy||pin.length!=4)return;
    setState(()=>busy=true);
    final ok=await LocalSecurity.action('unlock',pin);
    if(!mounted)return;
    if(ok){widget.onUnlock();return;}
    setState((){busy=false;pin='';error=tr('پین اشتباه است. پس از پنج تلاش، ۳۰ ثانیه صبر کنید.','Wrong PIN. After five attempts, wait 30 seconds.');});
  }
  Future<void> _bio() async {
    if(busy)return;setState(()=>busy=true);
    final ok=await LocalSecurity.biometric(enable:false);
    if(!mounted)return;
    if(ok){widget.onUnlock();return;}setState(()=>busy=false);
  }
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:340),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Icon(Icons.lock_outline,size:48),const SizedBox(height:12),Text(tr('ورود به کمپس‌لایف','Unlock CampusLife'),style:Theme.of(context).textTheme.headlineMedium),
    Text(tr('پین ۴ رقمی را وارد کنید','Enter your four-digit PIN')),const SizedBox(height:20),
    Row(mainAxisAlignment:MainAxisAlignment.center,children:[for(int i=0;i<4;i++)Padding(padding:const EdgeInsets.all(8),child:Icon(i<pin.length?Icons.circle:Icons.circle_outlined,size:16))]),
    if(error!=null)Text(error!,textAlign:TextAlign.center,style:TextStyle(color:Theme.of(context).colorScheme.error)),
    const SizedBox(height:12),Directionality(textDirection:TextDirection.ltr,child:GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:3,mainAxisSpacing:8,crossAxisSpacing:8,childAspectRatio:1.55,children:[
      for(final n in ['1','2','3','4','5','6','7','8','9','','0','⌫']) if(n.isEmpty)const SizedBox.shrink() else OutlinedButton(onPressed:busy?null:(){if(n=='⌫'){if(pin.isNotEmpty)setState(()=>pin=pin.substring(0,pin.length-1));}else if(pin.length<4){setState(()=>pin+=n);if(pin.length==4)_verify();}},child:Text(AppLocale.english?n:n.replaceAllMapped(RegExp(r'[0-9]'),(m)=>'۰۱۲۳۴۵۶۷۸۹'[int.parse(m.group(0)!)]),style:const TextStyle(fontSize:24))),
    ])),if(widget.allowBiometric)TextButton.icon(onPressed:busy?null:_bio,icon:const Icon(Icons.fingerprint),label:Text(tr('ورود با اثر انگشت','Biometric unlock'))),
  ]))))));
}
