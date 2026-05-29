import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/shared_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey=GlobalKey<FormState>();
  late TextEditingController _name,_email,_phone,_address;
  bool _saving=false;

  @override
  void initState(){
    super.initState();
    final a=context.read<AuthProvider>();
    _name=TextEditingController(text:a.userName);
    _email=TextEditingController(text:a.userEmail);
    _phone=TextEditingController(text:a.userPhone);
    _address=TextEditingController(text:a.userAddress);
  }

  @override
  void dispose(){for(final c in [_name,_email,_phone,_address])c.dispose();super.dispose();}

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(()=>_saving=true);
    final ok=await context.read<AuthProvider>().updateProfile(
        name:_name.text,phone:_phone.text,address:_address.text);
    if (!mounted) return;
    setState(()=>_saving=false);
    if (ok){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:Text('Profile updated!',style:GoogleFonts.jost()),
        backgroundColor:AppColors.success,behavior:SnackBarBehavior.floating,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:AppColors.background,
    appBar:AppBar(title: const Text('Edit Profile'),
        leading:IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:20),
            onPressed:()=>Navigator.pop(context))),
    body:SingleChildScrollView(padding: const EdgeInsets.all(20),
      child:Form(key:_formKey,child:Column(children:[
        Center(child:Stack(children:[
          Container(width:90,height:90,
            decoration:BoxDecoration(color:AppColors.primary,shape:BoxShape.circle,
                border:Border.all(color:AppColors.accent,width:2)),
            child:Center(child:Consumer<AuthProvider>(builder:(_,a,__)=>
              Text(a.userName.isNotEmpty?a.userName[0].toUpperCase():'U',
                style:GoogleFonts.cormorantGaramond(fontSize:36,fontWeight:FontWeight.w700,color:AppColors.white))))),
          Positioned(right:0,bottom:0,
            child:Container(padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color:AppColors.accent,shape:BoxShape.circle),
              child: const Icon(Icons.camera_alt_rounded,size:16,color:Colors.white))),
        ])),
        const SizedBox(height:8),
        Text('Tap to change photo',style:GoogleFonts.jost(fontSize:12,color:AppColors.textMedium)),
        const SizedBox(height:28),
        TextFormField(controller:_name,
          decoration: const InputDecoration(labelText:'Full Name',
              prefixIcon:Icon(Icons.person_outline,size:20,color:AppColors.textMedium)),
          validator:(v)=>v==null||v.trim().isEmpty?'Required':null),
        const SizedBox(height:14),
        TextFormField(controller:_email,readOnly:true,
          decoration: const InputDecoration(labelText:'Email Address',
              prefixIcon:Icon(Icons.email_outlined,size:20,color:AppColors.textMedium))),
        const SizedBox(height:14),
        TextFormField(controller:_phone,keyboardType:TextInputType.phone,
          decoration: const InputDecoration(labelText:'Phone Number',
              prefixIcon:Icon(Icons.phone_outlined,size:20,color:AppColors.textMedium))),
        const SizedBox(height:14),
        TextFormField(controller:_address,maxLines:2,
          decoration: const InputDecoration(labelText:'Address',
              prefixIcon:Icon(Icons.home_outlined,size:20,color:AppColors.textMedium))),
        const SizedBox(height:28),
        PrimaryButton(text:'Save Changes',onPressed:_save,isLoading:_saving),
      ]))));
}
