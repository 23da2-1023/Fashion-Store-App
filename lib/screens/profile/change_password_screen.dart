import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey=GlobalKey<FormState>();
  final _cur=TextEditingController();
  final _new=TextEditingController();
  final _confirm=TextEditingController();
  bool _o1=true,_o2=true,_o3=true,_saving=false;

  @override
  void dispose(){for(final c in [_cur,_new,_confirm])c.dispose();super.dispose();}

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(()=>_saving=true);
    final ok=await context.read<AuthProvider>().changePassword(
        currentPassword:_cur.text, newPassword:_new.text);
    if (!mounted) return;
    setState(()=>_saving=false);
    if (ok){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:Text('Password updated!',style:GoogleFonts.jost()),
        backgroundColor:AppColors.success,behavior:SnackBarBehavior.floating,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
      Navigator.pop(context);
    } else {
      final err=context.read<AuthProvider>().errorMessage??'Failed';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:Text(err,style:GoogleFonts.jost()),
        backgroundColor:AppColors.error,behavior:SnackBarBehavior.floating,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
    }
  }

  Widget _pField(String lbl, TextEditingController c, bool obs, VoidCallback toggle, String? Function(String?) v)=>
    TextFormField(controller:c,obscureText:obs,validator:v,
      decoration:InputDecoration(labelText:lbl,
          prefixIcon: const Icon(Icons.lock_outline,size:20,color:AppColors.textMedium),
          suffixIcon:GestureDetector(onTap:toggle,
              child:Icon(obs?Icons.visibility_outlined:Icons.visibility_off_outlined,
                  size:20,color:AppColors.textMedium))));

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppColors.background,
    appBar:AppBar(title: const Text('Change Password'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
    body:SingleChildScrollView(padding: const EdgeInsets.all(20),
      child:Form(key:_formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Container(padding: const EdgeInsets.all(16),
          decoration:BoxDecoration(color:AppColors.primaryLight,borderRadius:BorderRadius.circular(14)),
          child:Row(children:[
            const Icon(Icons.info_outline,color:AppColors.primary),
            const SizedBox(width:10),
            Expanded(child:Text('Password must be at least 8 characters.',
                style:GoogleFonts.jost(fontSize:13,color:AppColors.primary,height:1.4))),
          ])),
        const SizedBox(height:28),
        Text('Current Password',style:GoogleFonts.jost(fontWeight:FontWeight.w600,color:AppColors.textDark)),
        const SizedBox(height:8),
        _pField('Current Password',_cur,_o1,()=>setState(()=>_o1=!_o1),
            (v)=>v!.isEmpty?'Required':null),
        const SizedBox(height:20),
        Text('New Password',style:GoogleFonts.jost(fontWeight:FontWeight.w600,color:AppColors.textDark)),
        const SizedBox(height:8),
        _pField('New Password',_new,_o2,()=>setState(()=>_o2=!_o2),
            (v)=>v!.length<8?'At least 8 characters':null),
        const SizedBox(height:14),
        _pField('Confirm New Password',_confirm,_o3,()=>setState(()=>_o3=!_o3),
            (v)=>v!=_new.text?'Passwords do not match':null),
        const SizedBox(height:32),
        PrimaryButton(text:'Update Password',onPressed:_save,isLoading:_saving),
      ]))));
}
