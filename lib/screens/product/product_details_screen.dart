import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});
  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen>
    with TickerProviderStateMixin {
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;
  int _imgIndex = 0;
  late TabController _tabCtrl;
  late AnimationController _btnAnim;
  late Animation<double> _btnScale;

  List<String> get _images => [widget.product.imageUrl, ...widget.product.additionalImages];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length:3, vsync:this);
    _btnAnim = AnimationController(vsync:this, duration: const Duration(milliseconds:150));
    _btnScale = Tween<double>(begin:1.0,end:0.95).animate(
        CurvedAnimation(parent:_btnAnim, curve:Curves.easeIn));
    if (widget.product.sizes.isNotEmpty) _selectedSize = widget.product.sizes.first;
    if (widget.product.colors.isNotEmpty) _selectedColor = widget.product.colors.first;
  }

  @override
  void dispose() { _tabCtrl.dispose(); _btnAnim.dispose(); super.dispose(); }

  void _addToCart() async {
    if (_selectedSize==null && widget.product.sizes.isNotEmpty) {
      _snack('Please select a size', isError:true); return;
    }
    if (_selectedColor==null && widget.product.colors.isNotEmpty) {
      _snack('Please select a color', isError:true); return;
    }
    final cart = context.read<CartProvider>();
    final auth = context.read<AuthProvider>();
    await _btnAnim.forward();
    await _btnAnim.reverse();
    if (!mounted) return;
    await cart.addItem(auth.uid, widget.product, _selectedSize??'', _selectedColor??'', quantity:_quantity);
    if (!mounted) return;
    _snack('Added to cart!');
  }

  void _snack(String msg, {bool isError=false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style:GoogleFonts.jost(fontSize:14)),
      backgroundColor: isError?AppColors.error:AppColors.primary,
      behavior:SnackBarBehavior.floating,
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(10)),
      action: isError?null:SnackBarAction(label:'View Cart',textColor:AppColors.accent,
          onPressed:()=>Navigator.pushNamed(context, AppRouter.cart))));
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = context.watch<WishlistProvider>();
    final isW = wishlist.isWishlisted(widget.product.id);
    final p = widget.product;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(slivers:[
        SliverAppBar(expandedHeight:400, pinned:true, backgroundColor:AppColors.primary,
          leading: Container(margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(color:AppColors.white,shape:BoxShape.circle,
                boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.1),blurRadius:8)]),
            child: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded,size:18,color:AppColors.textDark),
                onPressed:()=>Navigator.pop(context))),
          actions:[
            Container(margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color:AppColors.white,shape:BoxShape.circle,
                  boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.1),blurRadius:8)]),
              child: IconButton(icon:Icon(isW?Icons.favorite:Icons.favorite_border,
                  size:20,color:isW?AppColors.error:AppColors.textDark),
                  onPressed:()=>wishlist.toggle(p))),
          ],
          flexibleSpace: FlexibleSpaceBar(background:Stack(children:[
            PageView.builder(itemCount:_images.length,
              onPageChanged:(i)=>setState(()=>_imgIndex=i),
              itemBuilder:(_,i)=>i==0
                  ? Hero(tag:'product_${p.id}',
                      child:Image.network(_images[i],fit:BoxFit.cover,
                          errorBuilder:(_,__,___)=>Container(color:AppColors.background)))
                  : Image.network(_images[i],fit:BoxFit.cover,
                      errorBuilder:(_,__,___)=>Container(color:AppColors.background))),
            if (_images.length>1) Positioned(bottom:16,left:0,right:0,
              child:Row(mainAxisAlignment:MainAxisAlignment.center,
                children:List.generate(_images.length,(i)=>AnimatedContainer(
                  duration: const Duration(milliseconds:300),
                  margin: const EdgeInsets.symmetric(horizontal:3),
                  width:_imgIndex==i?20:6, height:6,
                  decoration:BoxDecoration(
                    color:_imgIndex==i?AppColors.accent:Colors.white.withOpacity(0.6),
                    borderRadius:BorderRadius.circular(3)))))),
            if (p.hasDiscount) Positioned(top:54,right:14,
              child:Container(padding: const EdgeInsets.symmetric(horizontal:10,vertical:6),
                decoration:BoxDecoration(color:AppColors.error,borderRadius:BorderRadius.circular(8)),
                child:Text('-${p.discountPercent.toInt()}%',
                    style:GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w700,color:Colors.white)))),
          ]))),
        SliverToBoxAdapter(child:Container(
          decoration: const BoxDecoration(color:AppColors.white,
              borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
          padding: const EdgeInsets.all(20),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[
              Container(padding: const EdgeInsets.symmetric(horizontal:10,vertical:4),
                decoration:BoxDecoration(color:AppColors.accentLight,borderRadius:BorderRadius.circular(6)),
                child:Text(p.brand,style:GoogleFonts.jost(fontSize:11,fontWeight:FontWeight.w700,
                    color:AppColors.accent,letterSpacing:1))),
              if (p.stock<10) Padding(padding: const EdgeInsets.only(left:10),
                child:Text('${p.stock} left',style:GoogleFonts.jost(fontSize:12,
                    color:AppColors.error,fontWeight:FontWeight.w600))),
            ]),
            const SizedBox(height:10),
            Text(p.name,style:GoogleFonts.cormorantGaramond(fontSize:26,
                fontWeight:FontWeight.w700,color:AppColors.textDark)),
            const SizedBox(height:8),
            RatingStars(rating:p.rating,reviewCount:p.reviewCount),
            const SizedBox(height:12),
            Row(children:[
              Text('\$${p.price.toStringAsFixed(2)}',style:GoogleFonts.cormorantGaramond(
                  fontSize:28,fontWeight:FontWeight.w700,color:AppColors.primary)),
              if (p.hasDiscount)...[
                const SizedBox(width:10),
                Text('\$${p.originalPrice!.toStringAsFixed(2)}',style:GoogleFonts.jost(
                    fontSize:16,color:AppColors.textLight,decoration:TextDecoration.lineThrough)),
              ],
            ]),
            const SizedBox(height:20),
            const Divider(),
            const SizedBox(height:16),
            // Colors
            if (p.colors.isNotEmpty)...[
              Row(children:[
                Text('Color: ',style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:15)),
                Text(_selectedColor??'',style:GoogleFonts.jost(fontSize:15,
                    color:AppColors.primary,fontWeight:FontWeight.w600)),
              ]),
              const SizedBox(height:10),
              Wrap(spacing:8,children:p.colors.map((c){
                final sel=_selectedColor==c;
                return GestureDetector(onTap:()=>setState(()=>_selectedColor=c),
                  child:AnimatedContainer(duration: const Duration(milliseconds:200),
                    padding: const EdgeInsets.symmetric(horizontal:16,vertical:8),
                    decoration:BoxDecoration(
                      color:sel?AppColors.primary:AppColors.background,
                      borderRadius:BorderRadius.circular(20),
                      border:Border.all(color:sel?AppColors.primary:AppColors.divider,width:1.5)),
                    child:Text(c,style:GoogleFonts.jost(fontSize:13,
                        fontWeight:sel?FontWeight.w600:FontWeight.w400,
                        color:sel?AppColors.white:AppColors.textMedium))));
              }).toList()),
              const SizedBox(height:16),
            ],
            // Sizes
            if (p.sizes.isNotEmpty)...[
              Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
                Row(children:[
                  Text('Size: ',style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:15)),
                  Text(_selectedSize??'',style:GoogleFonts.jost(fontSize:15,
                      color:AppColors.primary,fontWeight:FontWeight.w600)),
                ]),
                TextButton.icon(onPressed:(){},
                  icon: const Icon(Icons.straighten_rounded,size:16),
                  label:Text('Size Guide',style:GoogleFonts.jost(fontSize:13)),
                  style:TextButton.styleFrom(foregroundColor:AppColors.accent)),
              ]),
              const SizedBox(height:10),
              Wrap(spacing:8,children:p.sizes.map((s){
                final sel=_selectedSize==s;
                return GestureDetector(onTap:()=>setState(()=>_selectedSize=s),
                  child:AnimatedContainer(duration: const Duration(milliseconds:200),
                    width:50,height:50,
                    decoration:BoxDecoration(
                      color:sel?AppColors.primary:AppColors.white,
                      borderRadius:BorderRadius.circular(12),
                      border:Border.all(color:sel?AppColors.primary:AppColors.divider,width:1.5)),
                    child:Center(child:Text(s,style:GoogleFonts.jost(fontSize:13,
                        fontWeight:FontWeight.w600,
                        color:sel?AppColors.white:AppColors.textDark)))));
              }).toList()),
              const SizedBox(height:16),
            ],
            // Quantity
            Row(children:[
              Text('Quantity:',style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:15)),
              const SizedBox(width:16),
              Container(decoration:BoxDecoration(border:Border.all(color:AppColors.divider),
                  borderRadius:BorderRadius.circular(12)),
                child:Row(mainAxisSize:MainAxisSize.min,children:[
                  IconButton(icon: const Icon(Icons.remove_rounded,size:18),
                      onPressed:_quantity>1?()=>setState(()=>_quantity--):null,
                      color:_quantity>1?AppColors.textDark:AppColors.textLight,
                      constraints: const BoxConstraints(), padding: const EdgeInsets.all(10)),
                  SizedBox(width:40,child:Text('$_quantity',
                      style:GoogleFonts.jost(fontWeight:FontWeight.w700,fontSize:16,color:AppColors.textDark),
                      textAlign:TextAlign.center)),
                  IconButton(icon: const Icon(Icons.add_rounded,size:18),
                      onPressed:_quantity<p.stock?()=>setState(()=>_quantity++):null,
                      color:_quantity<p.stock?AppColors.textDark:AppColors.textLight,
                      constraints: const BoxConstraints(), padding: const EdgeInsets.all(10)),
                ])),
            ]),
            const SizedBox(height:20),
            const Divider(),
            TabBar(controller:_tabCtrl,labelColor:AppColors.primary,
                unselectedLabelColor:AppColors.textMedium,indicatorColor:AppColors.accent,
                labelStyle:GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600),
                tabs: const [Tab(text:'Description'),Tab(text:'Details'),Tab(text:'Reviews')]),
            SizedBox(height:160,child:TabBarView(controller:_tabCtrl,children:[
              Padding(padding: const EdgeInsets.symmetric(vertical:12),
                child:Text(p.description,style:GoogleFonts.jost(fontSize:14,
                    color:AppColors.textMedium,height:1.7))),
              Padding(padding: const EdgeInsets.symmetric(vertical:12),
                child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  _dRow('Category',p.category),_dRow('Brand',p.brand),
                  _dRow('Rating','${p.rating} (${p.reviewCount} reviews)'),
                  _dRow('Stock','${p.stock} available'),
                ])),
              ListView(padding: const EdgeInsets.symmetric(vertical:12),children:[
                _ReviewItem(name:'Sarah M.',rating:5,comment:'Absolutely love this! Great quality.',date:'2 weeks ago'),
                _ReviewItem(name:'Priya K.',rating:4,comment:'Beautiful piece, fits perfectly.',date:'1 month ago'),
              ]),
            ])),
            const SizedBox(height:100),
          ]))),
      ]),
      bottomNavigationBar:Container(
        padding: const EdgeInsets.fromLTRB(16,12,16,28),
        decoration:BoxDecoration(color:AppColors.white,
            boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.08),blurRadius:16,offset: const Offset(0,-4))]),
        child:Row(children:[
          Container(height:52,width:52,
            decoration:BoxDecoration(border:Border.all(color:AppColors.primary,width:1.5),
                borderRadius:BorderRadius.circular(12)),
            child:IconButton(
                icon:Icon(isW?Icons.favorite:Icons.favorite_border,
                    color:isW?AppColors.error:AppColors.primary),
                onPressed:()=>wishlist.toggle(p))),
          const SizedBox(width:12),
          Expanded(child:ScaleTransition(scale:_btnScale,
            child:PrimaryButton(text:'Add to Cart',icon:Icons.shopping_bag_outlined,
                onPressed:_addToCart))),
        ]),
      ),
    );
  }

  Widget _dRow(String l, String v) => Padding(padding: const EdgeInsets.symmetric(vertical:4),
    child:Row(children:[
      SizedBox(width:80,child:Text(l,style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium))),
      const Text(' · '),
      Text(v,style:GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w600,color:AppColors.textDark)),
    ]));
}

class _ReviewItem extends StatelessWidget {
  final String name,comment,date; final int rating;
  const _ReviewItem({required this.name,required this.rating,required this.comment,required this.date});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom:12),
    child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      CircleAvatar(radius:18,backgroundColor:AppColors.primaryLight,
        child:Text(name[0],style:GoogleFonts.jost(fontWeight:FontWeight.w700,color:AppColors.primary))),
      const SizedBox(width:10),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Text(name,style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:13)),
          const Spacer(),
          Text(date,style:GoogleFonts.jost(fontSize:11,color:AppColors.textLight)),
        ]),
        const SizedBox(height:2),
        Row(children:List.generate(5,(i)=>Icon(
          i<rating?Icons.star_rounded:Icons.star_outline_rounded,
          color:AppColors.accent,size:14))),
        const SizedBox(height:4),
        Text(comment,style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium)),
      ])),
    ]));
}
