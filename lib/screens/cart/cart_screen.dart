import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';
import '../main_navigation.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.read<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Cart'), automaticallyImplyLeading:false,
        actions:[if(cart.items.isNotEmpty) TextButton(
          onPressed:()=>_confirmClear(context,cart,auth.uid),
          child:Text('Clear All',style:GoogleFonts.jost(color:AppColors.white,fontSize:13)))]),
      body: cart.isLoading
          ? const Center(child:CircularProgressIndicator(color:AppColors.primary))
          : cart.items.isEmpty
              ? EmptyStateWidget(icon:Icons.shopping_bag_outlined,
                  title:'Your Cart is Empty',
                  subtitle:"Looks like you haven't added anything yet.\nStart exploring our collections!",
                  actionText:'Start Shopping',
                  onAction:(){
                    final nav = context.findAncestorStateOfType<MainNavigationState>();
                    nav!=null ? nav.switchTab(0) : Navigator.pushNamedAndRemoveUntil(context,AppRouter.home,(_)=>false);
                  })
              : Column(children:[
                  Expanded(child:ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.items.length,
                    itemBuilder:(_,i){
                      final item = cart.items[i];
                      return Dismissible(
                        key:ValueKey(item.cartItemId),
                        direction:DismissDirection.endToStart,
                        background:Container(margin: const EdgeInsets.only(bottom:12),
                          decoration:BoxDecoration(color:AppColors.error,borderRadius:BorderRadius.circular(16)),
                          alignment:Alignment.centerRight,
                          padding: const EdgeInsets.only(right:20),
                          child: const Icon(Icons.delete_outline_rounded,color:Colors.white,size:26)),
                        onDismissed:(_)=>cart.removeItem(auth.uid,item.cartItemId),
                        child:Container(margin: const EdgeInsets.only(bottom:12),
                          padding: const EdgeInsets.all(12),
                          decoration:BoxDecoration(color:AppColors.white,
                            borderRadius:BorderRadius.circular(16),
                            boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:10,offset: const Offset(0,4))]),
                          child:Row(children:[
                            ClipRRect(borderRadius:BorderRadius.circular(12),
                              child:Image.network(item.product.imageUrl,width:90,height:100,fit:BoxFit.cover,
                                  errorBuilder:(_,__,___)=>Container(width:90,height:100,color:AppColors.background,
                                      child: const Icon(Icons.image_outlined,color:AppColors.textLight)))),
                            const SizedBox(width:12),
                            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                              Text(item.product.brand,style:GoogleFonts.jost(fontSize:10,fontWeight:FontWeight.w600,
                                  color:AppColors.accent,letterSpacing:1)),
                              Text(item.product.name,style:GoogleFonts.cormorantGaramond(fontSize:16,
                                  fontWeight:FontWeight.w600,color:AppColors.textDark),
                                  maxLines:2,overflow:TextOverflow.ellipsis),
                              const SizedBox(height:4),
                              Row(children:[
                                if(item.size.isNotEmpty) _tag('Size: ${item.size}'),
                                const SizedBox(width:6),
                                if(item.color.isNotEmpty) _tag(item.color),
                              ]),
                              const SizedBox(height:8),
                              Row(children:[
                                Text('\$${item.product.price.toStringAsFixed(2)}',
                                    style:GoogleFonts.jost(fontSize:14,fontWeight:FontWeight.w700,color:AppColors.primary)),
                                const Spacer(),
                                Container(decoration:BoxDecoration(border:Border.all(color:AppColors.divider),
                                    borderRadius:BorderRadius.circular(10)),
                                  child:Row(mainAxisSize:MainAxisSize.min,children:[
                                    GestureDetector(onTap:item.quantity>1?()=>cart.updateQuantity(auth.uid,item.cartItemId,item.quantity-1):null,
                                      child:Container(padding: const EdgeInsets.all(6),
                                          child:Icon(Icons.remove_rounded,size:16,
                                              color:item.quantity>1?AppColors.textDark:AppColors.textLight))),
                                    Padding(padding: const EdgeInsets.symmetric(horizontal:10),
                                      child:Text('${item.quantity}',style:GoogleFonts.jost(fontWeight:FontWeight.w700,fontSize:14))),
                                    GestureDetector(onTap:()=>cart.updateQuantity(auth.uid,item.cartItemId,item.quantity+1),
                                      child:Container(padding: const EdgeInsets.all(6),
                                          child: const Icon(Icons.add_rounded,size:16,color:AppColors.textDark))),
                                  ])),
                              ]),
                            ])),
                          ])));
                    })),
                  // Summary
                  Container(padding: const EdgeInsets.fromLTRB(20,20,20,32),
                    decoration:BoxDecoration(color:AppColors.white,
                      borderRadius: const BorderRadius.vertical(top:Radius.circular(24)),
                      boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.08),blurRadius:16,offset: const Offset(0,-4))]),
                    child:Column(children:[
                      _sumRow('Subtotal (${cart.itemCount} items)','\$${cart.subtotal.toStringAsFixed(2)}'),
                      const SizedBox(height:8),
                      _sumRow('Delivery',cart.deliveryFee==0?'FREE':'\$${cart.deliveryFee.toStringAsFixed(2)}',
                          valueColor:cart.deliveryFee==0?AppColors.success:null),
                      const Padding(padding:EdgeInsets.symmetric(vertical:12),child:Divider()),
                      _sumRow('Total','\$${cart.total.toStringAsFixed(2)}',bold:true),
                      const SizedBox(height:16),
                      PrimaryButton(text:'Proceed to Checkout',icon:Icons.arrow_forward_rounded,
                          onPressed:()=>Navigator.pushNamed(context,AppRouter.checkout)),
                    ])),
                ]),
    );
  }

  Widget _tag(String l) => Container(
    padding: const EdgeInsets.symmetric(horizontal:8,vertical:3),
    decoration:BoxDecoration(color:AppColors.background,borderRadius:BorderRadius.circular(6)),
    child:Text(l,style:GoogleFonts.jost(fontSize:11,color:AppColors.textMedium,fontWeight:FontWeight.w500)));

  Widget _sumRow(String l, String v, {bool bold=false, Color? valueColor}) =>
    Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      Text(l,style:GoogleFonts.jost(fontSize:bold?16:14,fontWeight:bold?FontWeight.w700:FontWeight.w400,color:AppColors.textDark)),
      Text(v,style:GoogleFonts.jost(fontSize:bold?18:14,fontWeight:bold?FontWeight.w700:FontWeight.w600,
          color:valueColor??(bold?AppColors.primary:AppColors.textDark))),
    ]);

  void _confirmClear(BuildContext ctx, CartProvider cart, String uid) {
    showDialog(context:ctx,builder:(_)=>AlertDialog(
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      title:Text('Clear Cart',style:GoogleFonts.cormorantGaramond(fontSize:20,fontWeight:FontWeight.w700)),
      content:Text('Remove all items from your cart?',style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium)),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx),child:Text('Cancel',style:GoogleFonts.jost(color:AppColors.textMedium))),
        ElevatedButton(
          onPressed:(){ cart.clearCart(uid); Navigator.pop(ctx); },
          style:ElevatedButton.styleFrom(backgroundColor:AppColors.error),
          child:Text('Clear',style:GoogleFonts.jost(color:Colors.white))),
      ]));
  }
}
