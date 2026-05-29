import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _push=true,_email=true,_orders=true,_promo=false,_dark=false,_bio=false;
  String _lang='English',_currency='USD';

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppColors.background,
    appBar:AppBar(title: const Text('Settings'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
    body:ListView(padding: const EdgeInsets.all(16),children:[
      _Section('NOTIFICATIONS',[
        _Switch('Push Notifications',Icons.notifications_outlined,_push,(v)=>setState(()=>_push=v)),
        _Switch('Email Notifications',Icons.email_outlined,_email,(v)=>setState(()=>_email=v)),
        _Switch('Order Updates',Icons.local_shipping_outlined,_orders,(v)=>setState(()=>_orders=v)),
        _Switch('Promotions & Deals',Icons.local_offer_outlined,_promo,(v)=>setState(()=>_promo=v)),
      ]),
      const SizedBox(height:16),
      _Section('APPEARANCE',[
        _Switch('Dark Mode',Icons.dark_mode_outlined,_dark,(v)=>setState(()=>_dark=v),sub:'Coming soon'),
        _Drop('Language',Icons.language_outlined,_lang,
            ['English','Sinhala','Tamil','French','German'],(v)=>setState(()=>_lang=v!)),
        _Drop('Currency',Icons.attach_money_rounded,_currency,
            ['USD','LKR','EUR','GBP','AUD'],(v)=>setState(()=>_currency=v!)),
      ]),
      const SizedBox(height:16),
      _Section('SECURITY',[
        _Switch('Biometric Login',Icons.fingerprint_rounded,_bio,(v)=>setState(()=>_bio=v),
            sub:'Use fingerprint or Face ID'),
        _Arrow('Two-Factor Authentication',Icons.security_outlined,()=>_snack()),
      ]),
      const SizedBox(height:16),
      _Section('DATA & STORAGE',[
        _Arrow('Clear Cache',Icons.delete_outline_rounded,()=>_confirmClear()),
        _Arrow('Download My Data',Icons.download_outlined,()=>_snack()),
        _Arrow('Delete Account',Icons.person_remove_outlined,()=>_snack(),isRed:true),
      ]),
      const SizedBox(height:20),
      Center(child:Text('The Style Hub v2.0.0',style:GoogleFonts.jost(fontSize:12,color:AppColors.textLight))),
      const SizedBox(height:20),
    ]),
  );

  void _snack([String msg='Coming soon!']) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content:Text(msg,style:GoogleFonts.jost()),backgroundColor:AppColors.primary,
    behavior:SnackBarBehavior.floating,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));

  void _confirmClear() => showDialog(context:context,builder:(_)=>AlertDialog(
    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
    title:Text('Clear Cache',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
    content:Text('Clear all cached data?',style:GoogleFonts.jost(fontSize:14)),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(context),child:Text('Cancel',style:GoogleFonts.jost())),
      ElevatedButton(onPressed:(){Navigator.pop(context);_snack('Cache cleared!');},
          child:const Text('Clear')),
    ]));

  Widget _Section(String title, List<Widget> items)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Padding(padding: const EdgeInsets.only(left:4,bottom:8),
        child:Text(title,style:GoogleFonts.jost(fontSize:11,fontWeight:FontWeight.w700,
            color:AppColors.textLight,letterSpacing:1.2))),
    Container(decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(16),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.04),blurRadius:8,offset: const Offset(0,3))]),
      child:Column(children:items.asMap().entries.map((e)=>Column(children:[
        if(e.key>0) const Padding(padding:EdgeInsets.symmetric(horizontal:16),child:Divider(height:1)),
        e.value,
      ])).toList())),
  ]);

  Widget _Switch(String label,IconData icon,bool val,ValueChanged<bool> onChange,{String? sub})=>ListTile(
    leading:Container(padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color:AppColors.background,shape:BoxShape.circle),
        child:Icon(icon,color:AppColors.primary,size:20)),
    title:Text(label,style:GoogleFonts.jost(fontSize:14,fontWeight:FontWeight.w500)),
    subtitle:sub!=null?Text(sub,style:GoogleFonts.jost(fontSize:11,color:AppColors.textLight)):null,
    trailing:Switch.adaptive(value:val,onChanged:onChange,
        activeTrackColor:AppColors.primary,
        inactiveTrackColor:AppColors.divider,
        thumbColor:WidgetStateProperty.all(AppColors.white)),
    contentPadding: const EdgeInsets.symmetric(horizontal:16,vertical:4));

  Widget _Drop(String label,IconData icon,String val,List<String> opts,ValueChanged<String?> onChange)=>ListTile(
    leading:Container(padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color:AppColors.background,shape:BoxShape.circle),
        child:Icon(icon,color:AppColors.primary,size:20)),
    title:Text(label,style:GoogleFonts.jost(fontSize:14,fontWeight:FontWeight.w500)),
    trailing:DropdownButton<String>(value:val,underline: const SizedBox(),
        style:GoogleFonts.jost(fontSize:13,color:AppColors.primary,fontWeight:FontWeight.w600),
        items:opts.map((o)=>DropdownMenuItem(value:o,child:Text(o))).toList(),onChanged:onChange),
    contentPadding: const EdgeInsets.symmetric(horizontal:16,vertical:4));

  Widget _Arrow(String label,IconData icon,VoidCallback onTap,{bool isRed=false})=>ListTile(
    onTap:onTap,
    leading:Container(padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color:AppColors.background,shape:BoxShape.circle),
        child:Icon(icon,color:isRed?AppColors.error:AppColors.primary,size:20)),
    title:Text(label,style:GoogleFonts.jost(fontSize:14,fontWeight:FontWeight.w500,
        color:isRed?AppColors.error:AppColors.textDark)),
    trailing:Icon(Icons.arrow_forward_ios_rounded,size:14,color:isRed?AppColors.error:AppColors.textLight),
    contentPadding: const EdgeInsets.symmetric(horizontal:16,vertical:4));
}
