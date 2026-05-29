import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';
import '../main_navigation.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context){
    final wishlist = context.watch<WishlistProvider>();
    final cart     = context.read<CartProvider>();
    final auth     = context.read<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Wishlist'), automaticallyImplyLeading:false,
        actions:[if(wishlist.items.isNotEmpty) TextButton(
          onPressed:()=>_clearConfirm(context,wishlist),
          child:Text('Clear All',style:GoogleFonts.jost(color:AppColors.white,fontSize:13)))]),
      body: wishlist.items.isEmpty
          ? EmptyStateWidget(icon:Icons.favorite_border_rounded,
              title:'Your Wishlist is Empty',
              subtitle:'Save your favourite items here\nto revisit them later.',
              actionText:'Explore Collections',
              onAction:(){
                final nav=context.findAncestorStateOfType<MainNavigationState>();
                nav!=null?nav.switchTab(0):Navigator.pushNamedAndRemoveUntil(context,AppRouter.home,(_)=>false);
              })
          : Column(children:[
              Padding(padding: const EdgeInsets.fromLTRB(20,16,20,8),
                child:Row(children:[
                  Text('${wishlist.count} Items',style:GoogleFonts.jost(
                      fontSize:13,color:AppColors.textMedium,fontWeight:FontWeight.w500)),
                  const Spacer(),
                  GestureDetector(
                    onTap:(){
                      final count=wishlist.count;
                      final products=List.from(wishlist.items);
                      for(final p in products){
                        cart.addItem(auth.uid,p,
                            p.sizes.isNotEmpty?p.sizes.first:'',
                            p.colors.isNotEmpty?p.colors.first:'');
                        wishlist.remove(p.id);
                      }
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:Text('$count item${count!=1?'s':''} moved to cart',
                            style:GoogleFonts.jost()),
                        backgroundColor:AppColors.primary,behavior:SnackBarBehavior.floating,
                        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10)),
                        action:SnackBarAction(label:'View Cart',textColor:AppColors.accent,
                            onPressed:(){
                              final nav=context.findAncestorStateOfType<MainNavigationState>();
                              nav?.switchTab(2);
                            })));
                    },
                    child:Container(padding: const EdgeInsets.symmetric(horizontal:14,vertical:6),
                      decoration:BoxDecoration(color:AppColors.accent,borderRadius:BorderRadius.circular(20)),
                      child:Text('Add All to Cart',style:GoogleFonts.jost(
                          fontSize:12,fontWeight:FontWeight.w600,color:Colors.white)))),
                ])),
              Expanded(child:GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal:16,vertical:8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:0.62),
                itemCount: wishlist.items.length,
                itemBuilder:(_,i){
                  final p=wishlist.items[i];
                  return ProductCard(
                      product:p,
                      heroTagSuffix: 'wishlist',    // ← fix hero conflict
                      onTap:()=>Navigator.pushNamed(context,AppRouter.productDetails,arguments:p));
                })),
            ]),
    );
  }

  void _clearConfirm(BuildContext ctx, WishlistProvider w){
    showDialog(context:ctx,builder:(_)=>AlertDialog(
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      title:Text('Clear Wishlist',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
      content:Text('Remove all items?',style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium)),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),
            child:Text('Cancel',style:GoogleFonts.jost(color:AppColors.textMedium))),
        ElevatedButton(
          onPressed:(){ w.clear(); Navigator.pop(ctx); },
          style:ElevatedButton.styleFrom(backgroundColor:AppColors.error),
          child:Text('Clear',style:GoogleFonts.jost(color:Colors.white))),
      ]));
  }
}