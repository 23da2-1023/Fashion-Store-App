import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context){
    final auth    = context.watch<AuthProvider>();
    final cart    = context.watch<CartProvider>();
    final wish    = context.watch<WishlistProvider>();
    final orders  = context.watch<OrderProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers:[
        SliverAppBar(expandedHeight:200,pinned:true,automaticallyImplyLeading:false,
          backgroundColor:AppColors.primary,
          actions:[IconButton(icon: const Icon(Icons.settings_outlined,color:AppColors.white),
              onPressed:()=>Navigator.pushNamed(context,AppRouter.settings))],
          flexibleSpace:FlexibleSpaceBar(background:Container(
            decoration: const BoxDecoration(gradient:LinearGradient(
                begin:Alignment.topLeft,end:Alignment.bottomRight,
                colors:[AppColors.primary,Color(0xFF0A5951)])),
            child:SafeArea(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
              const SizedBox(height:20),
              Stack(children:[
                Container(width:80,height:80,
                  decoration:BoxDecoration(color:AppColors.white.withOpacity(0.15),
                    shape:BoxShape.circle,border:Border.all(color:AppColors.accent,width:2)),
                  child:Center(child:Text(
                    auth.userName.isNotEmpty?auth.userName[0].toUpperCase():'U',
                    style:GoogleFonts.cormorantGaramond(fontSize:32,fontWeight:FontWeight.w700,color:AppColors.white)))),
                Positioned(right:0,bottom:0,
                  child:GestureDetector(onTap:()=>Navigator.pushNamed(context,AppRouter.editProfile),
                    child:Container(padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color:AppColors.accent,shape:BoxShape.circle),
                      child: const Icon(Icons.edit_rounded,size:14,color:Colors.white)))),
              ]),
              const SizedBox(height:10),
              Text(auth.userName.isNotEmpty?auth.userName:'User',
                  style:GoogleFonts.cormorantGaramond(fontSize:22,fontWeight:FontWeight.w700,color:AppColors.white)),
              Text(auth.userEmail,style:GoogleFonts.jost(fontSize:13,color:AppColors.white.withOpacity(0.7))),
            ])))),
        ),
        SliverToBoxAdapter(child:Padding(padding: const EdgeInsets.all(20),
          child:Column(children:[
            // Stats
            Row(children:[
              _Stat(icon:Icons.shopping_bag_outlined,label:'Cart',value:'${cart.itemCount}'),
              const SizedBox(width:12),
              _Stat(icon:Icons.favorite_border_rounded,label:'Wishlist',value:'${wish.count}'),
              const SizedBox(width:12),
              _Stat(icon:Icons.receipt_long_outlined,label:'Orders',value:'${orders.count}'),
            ]),
            const SizedBox(height:24),
            _MenuSection(title:'ACCOUNT',items:[
              _MenuItem(icon:Icons.person_outline_rounded,label:'Edit Profile',
                  onTap:()=>Navigator.pushNamed(context,AppRouter.editProfile)),
              _MenuItem(icon:Icons.lock_outline_rounded,label:'Change Password',
                  onTap:()=>Navigator.pushNamed(context,AppRouter.changePassword)),
              _MenuItem(icon:Icons.location_on_outlined,label:'Saved Addresses',
                  onTap:()=>_showAddresses(context,auth)),
            ]),
            const SizedBox(height:16),
            _MenuSection(title:'SHOPPING',items:[
              _MenuItem(icon:Icons.receipt_long_outlined,label:'My Orders',
                  badge:orders.count>0?'${orders.count}':null,
                  onTap:()=>Navigator.pushNamed(context,AppRouter.orders)),
              _MenuItem(icon:Icons.local_offer_outlined,label:'Coupons & Offers',
                  badge:'2 Active',badgeColor:AppColors.success,onTap:(){}),
              _MenuItem(icon:Icons.star_outline_rounded,label:'Reviews & Ratings',onTap:(){}),
            ]),
            const SizedBox(height:16),
            _MenuSection(title:'SUPPORT',items:[
              _MenuItem(icon:Icons.settings_outlined,label:'Settings',
                  onTap:()=>Navigator.pushNamed(context,AppRouter.settings)),
              _MenuItem(icon:Icons.help_outline_rounded,label:'Help & Support',
                  onTap:()=>Navigator.pushNamed(context,AppRouter.help)),
              _MenuItem(icon:Icons.privacy_tip_outlined,label:'Privacy Policy',onTap:(){}),
            ]),
            const SizedBox(height:20),
            SizedBox(width:double.infinity,height:52,
              child:OutlinedButton.icon(
                onPressed:()=>_logout(context,auth),
                icon: const Icon(Icons.logout_rounded,color:AppColors.error),
                label:Text('Sign Out',style:GoogleFonts.jost(
                    color:AppColors.error,fontWeight:FontWeight.w600,fontSize:15)),
                style:OutlinedButton.styleFrom(
                    side: const BorderSide(color:AppColors.error),
                    shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))))),
            const SizedBox(height:30),
          ]))),
      ]),
    );
  }

  void _logout(BuildContext ctx, AuthProvider auth) {
    showDialog(context:ctx,builder:(_)=>AlertDialog(
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      title:Text('Sign Out',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
      content:Text('Are you sure you want to sign out?',
          style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium)),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),
            child:Text('Cancel',style:GoogleFonts.jost(color:AppColors.textMedium,fontWeight:FontWeight.w600))),
        ElevatedButton(
          onPressed:() async {
            Navigator.pop(ctx);
            await auth.logout();
            if (!ctx.mounted) return;
            Navigator.pushNamedAndRemoveUntil(ctx,AppRouter.login,(_)=>false);
          },
          style:ElevatedButton.styleFrom(backgroundColor:AppColors.error),
          child:Text('Sign Out',style:GoogleFonts.jost(color:Colors.white))),
      ]));
  }

  void _showAddresses(BuildContext ctx, AuthProvider auth){
    showModalBottomSheet(context:ctx,isScrollControlled:true,backgroundColor:Colors.transparent,
      builder:(_)=>_AddressSheet(auth:auth));
  }
}

class _Stat extends StatelessWidget {
  final IconData icon; final String label,value;
  const _Stat({required this.icon,required this.label,required this.value});
  @override
  Widget build(BuildContext context)=>Expanded(child:Container(
    padding: const EdgeInsets.symmetric(vertical:16),
    decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(14),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:8,offset: const Offset(0,3))]),
    child:Column(children:[
      Icon(icon,color:AppColors.primary,size:24),
      const SizedBox(height:6),
      Text(value,style:GoogleFonts.jost(fontSize:18,fontWeight:FontWeight.w700,color:AppColors.textDark)),
      Text(label,style:GoogleFonts.jost(fontSize:11,color:AppColors.textMedium)),
    ])));
}

class _MenuSection extends StatelessWidget {
  final String title; final List<_MenuItem> items;
  const _MenuSection({required this.title,required this.items});
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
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
}

class _MenuItem extends StatelessWidget {
  final IconData icon; final String label;
  final VoidCallback onTap; final String? badge;
  final Color? badgeColor;
  const _MenuItem({required this.icon,required this.label,required this.onTap,
    this.badge,this.badgeColor});
  @override
  Widget build(BuildContext context)=>ListTile(
    onTap:onTap,
    leading:Container(padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color:AppColors.background,shape:BoxShape.circle),
        child:Icon(icon,color:AppColors.primary,size:20)),
    title:Text(label,style:GoogleFonts.jost(fontSize:14,fontWeight:FontWeight.w500,color:AppColors.textDark)),
    trailing:Row(mainAxisSize:MainAxisSize.min,children:[
      if(badge!=null) Container(margin: const EdgeInsets.only(right:8),
        padding: const EdgeInsets.symmetric(horizontal:8,vertical:3),
        decoration:BoxDecoration(color:(badgeColor??AppColors.primary).withOpacity(0.1),
            borderRadius:BorderRadius.circular(20)),
        child:Text(badge!,style:GoogleFonts.jost(fontSize:11,fontWeight:FontWeight.w600,
            color:badgeColor??AppColors.primary))),
      const Icon(Icons.arrow_forward_ios_rounded,size:14,color:AppColors.textLight),
    ]),
    contentPadding: const EdgeInsets.symmetric(horizontal:16,vertical:4));
}

class _AddressSheet extends StatefulWidget {
  final AuthProvider auth;
  const _AddressSheet({required this.auth});
  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  bool _showForm=false;
  final _labelCtrl=TextEditingController();
  final _lineCtrl=TextEditingController();
  bool _saving=false;

  @override
  void dispose(){_labelCtrl.dispose();_lineCtrl.dispose();super.dispose();}

  void _save() async {
    if (_lineCtrl.text.trim().isEmpty) return;
    setState(()=>_saving=true);
    await widget.auth.updateProfile(address:_lineCtrl.text.trim());
    if (!mounted) return;
    setState((){_saving=false;_showForm=false;});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:Text('Address saved!',style:GoogleFonts.jost()),
      backgroundColor:AppColors.success,behavior:SnackBarBehavior.floating,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10))));
  }

  @override
  Widget build(BuildContext context){
    final auth=context.watch<AuthProvider>();
    return Padding(
      padding:EdgeInsets.only(bottom:MediaQuery.of(context).viewInsets.bottom),
      child:Container(
        decoration: const BoxDecoration(color:AppColors.white,
            borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
        padding: const EdgeInsets.all(24),
        child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Center(child:Container(width:40,height:4,
              decoration:BoxDecoration(color:AppColors.divider,borderRadius:BorderRadius.circular(2)))),
          const SizedBox(height:20),
          Text('Saved Addresses',style:GoogleFonts.cormorantGaramond(fontSize:22,fontWeight:FontWeight.w700)),
          const SizedBox(height:16),
          if (auth.userAddress.isNotEmpty)
            ListTile(contentPadding:EdgeInsets.zero,
              leading:Container(padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color:AppColors.primaryLight,shape:BoxShape.circle),
                  child: const Icon(Icons.home_outlined,color:AppColors.primary,size:18)),
              title:Text('Home',style:GoogleFonts.jost(fontWeight:FontWeight.w600)),
              subtitle:Text(auth.userAddress,
                  style:GoogleFonts.jost(fontSize:12,color:AppColors.textMedium)),
              trailing: const Icon(Icons.check_circle_rounded,color:AppColors.primary,size:20))
          else
            Text('No address saved yet.',style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium)),
          const SizedBox(height:8),
          if (!_showForm)
            GestureDetector(onTap:()=>setState(()=>_showForm=true),
              child:Container(padding: const EdgeInsets.all(14),
                decoration:BoxDecoration(border:Border.all(color:AppColors.primary.withOpacity(0.4)),
                    borderRadius:BorderRadius.circular(12)),
                child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                  const Icon(Icons.add_rounded,color:AppColors.primary,size:18),
                  const SizedBox(width:8),
                  Text('Add New Address',style:GoogleFonts.jost(fontWeight:FontWeight.w600,color:AppColors.primary)),
                ])))
          else
            Column(children:[
              TextFormField(controller:_lineCtrl,maxLines:2,
                  decoration: const InputDecoration(labelText:'Full Address',
                      prefixIcon:Icon(Icons.location_on_outlined,size:20,color:AppColors.textMedium))),
              const SizedBox(height:16),
              Row(children:[
                Expanded(child:OutlinedButton(onPressed:()=>setState(()=>_showForm=false),
                    child:Text('Cancel',style:GoogleFonts.jost(fontWeight:FontWeight.w600)))),
                const SizedBox(width:12),
                Expanded(child:ElevatedButton(
                  onPressed:_saving?null:_save,
                  style:ElevatedButton.styleFrom(backgroundColor:AppColors.accent,
                      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12))),
                  child:_saving?const SizedBox(width:18,height:18,
                      child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
                      :Text('Save',style:GoogleFonts.jost(color:Colors.white,fontWeight:FontWeight.w600)))),
              ]),
            ]),
          const SizedBox(height:16),
        ])));
  }
}
