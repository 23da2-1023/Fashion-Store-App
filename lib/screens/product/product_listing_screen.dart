import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/app_router.dart';
import '../../widgets/shared_widgets.dart';

class ProductListingScreen extends StatefulWidget {
  final String category;
  const ProductListingScreen({super.key, required this.category});
  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  bool _isGridView = true;
  String _sortBy = 'Featured';
  final List<String> _sortOptions = [
    'Featured','Price: Low to High','Price: High to Low','Newest','Best Rating',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().setCategory(widget.category);
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final cats = products.categories;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(products.selectedCategory=='All'?'All Products':products.selectedCategory),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size:20),
          onPressed: ()=>Navigator.pop(context)),
        actions: [
          IconButton(
            icon: Icon(_isGridView?Icons.view_list_rounded:Icons.grid_view_rounded, color:AppColors.white),
            onPressed: ()=>setState(()=>_isGridView=!_isGridView)),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color:AppColors.white),
            onPressed: _showFilter),
        ]),
      body: Column(children: [
        // Category tabs
        Container(color:AppColors.white,
          child: SizedBox(height:48,
            child: ListView.builder(scrollDirection:Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal:12, vertical:8),
              itemCount: cats.length,
              itemBuilder: (_,i) {
                final cat = cats[i];
                final sel = products.selectedCategory==cat;
                return GestureDetector(
                  onTap: ()=>context.read<ProductProvider>().setCategory(cat),
                  child: AnimatedContainer(duration: const Duration(milliseconds:200),
                    margin: const EdgeInsets.symmetric(horizontal:4),
                    padding: const EdgeInsets.symmetric(horizontal:16,vertical:6),
                    decoration: BoxDecoration(
                      color: sel?AppColors.primary:Colors.transparent,
                      borderRadius: BorderRadius.circular(20)),
                    child: Text(cat, style: GoogleFonts.jost(fontSize:13,
                        fontWeight: sel?FontWeight.w600:FontWeight.w400,
                        color: sel?AppColors.white:AppColors.textMedium))));
              }))),
        // Toolbar
        Padding(padding: const EdgeInsets.symmetric(horizontal:16, vertical:10),
          child: Row(children: [
            Text('${products.products.length} Products',
                style: GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w500,color:AppColors.textMedium)),
            const Spacer(),
            GestureDetector(onTap: _showSort,
              child: Row(children: [
                const Icon(Icons.sort_rounded, size:18, color:AppColors.primary),
                const SizedBox(width:4),
                Text(_sortBy, style: GoogleFonts.jost(fontSize:13,fontWeight:FontWeight.w500,color:AppColors.primary)),
              ])),
          ])),
        Expanded(child: products.isLoading
            ? const Center(child:CircularProgressIndicator(color:AppColors.primary))
            : products.products.isEmpty
                ? EmptyStateWidget(icon:Icons.search_off_rounded,
                    title:'No Products Found', subtitle:'Try adjusting your filters')
                : _isGridView
                    ? GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal:16, vertical:4),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:2, crossAxisSpacing:12, mainAxisSpacing:12,
                          childAspectRatio:0.62),   // ← consistent ratio
                        itemCount: products.products.length,
                        itemBuilder: (_,i) => ProductCard(
                          product: products.products[i],
                          heroTagSuffix: 'listing', // ← fix hero conflict
                          onTap:()=>Navigator.pushNamed(context, AppRouter.productDetails,
                              arguments: products.products[i])))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal:16, vertical:4),
                        itemCount: products.products.length,
                        itemBuilder: (_,i) => _ListCard(
                          product: products.products[i],
                          onTap:()=>Navigator.pushNamed(context, AppRouter.productDetails,
                              arguments: products.products[i])))),
      ]),
    );
  }

  void _showSort() {
    showModalBottomSheet(context: context, backgroundColor:Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(color:AppColors.white,
            borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize:MainAxisSize.min,
          crossAxisAlignment:CrossAxisAlignment.start, children: [
          Center(child:Container(width:40,height:4,
              decoration:BoxDecoration(color:AppColors.divider,borderRadius:BorderRadius.circular(2)))),
          const SizedBox(height:20),
          Text('Sort By', style:GoogleFonts.cormorantGaramond(fontSize:22,fontWeight:FontWeight.w700)),
          const SizedBox(height:16),
          ..._sortOptions.map((opt) => ListTile(
            title:Text(opt,style:GoogleFonts.jost(fontSize:15)),
            trailing:_sortBy==opt?const Icon(Icons.check_rounded,color:AppColors.primary):null,
            onTap:(){
              setState(()=>_sortBy=opt);
              context.read<ProductProvider>().setSortBy(opt);
              Navigator.pop(context);
            },
            contentPadding:EdgeInsets.zero)),
          const SizedBox(height:8),
        ])));
  }

  void _showFilter() {
    RangeValues range = const RangeValues(0,500);
    showModalBottomSheet(context: context, backgroundColor:Colors.transparent,
      builder: (_) => StatefulBuilder(builder:(ctx,setS)=>Container(
        decoration: const BoxDecoration(color:AppColors.white,
            borderRadius:BorderRadius.vertical(top:Radius.circular(24))),
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize:MainAxisSize.min, children: [
          Center(child:Container(width:40,height:4,
              decoration:BoxDecoration(color:AppColors.divider,borderRadius:BorderRadius.circular(2)))),
          const SizedBox(height:20),
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween, children: [
            Text('Filter',style:GoogleFonts.cormorantGaramond(fontSize:22,fontWeight:FontWeight.w700)),
            TextButton(onPressed:()=>setS(()=>range=const RangeValues(0,500)),
              child:Text('Reset',style:GoogleFonts.jost(color:AppColors.accent,fontWeight:FontWeight.w600))),
          ]),
          const SizedBox(height:16),
          Text('Price Range',style:GoogleFonts.jost(fontWeight:FontWeight.w600,fontSize:15)),
          const SizedBox(height:8),
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween, children: [
            Text('\$${range.start.toInt()}',style:GoogleFonts.jost(color:AppColors.primary,fontWeight:FontWeight.w600)),
            Text('\$${range.end.toInt()}',style:GoogleFonts.jost(color:AppColors.primary,fontWeight:FontWeight.w600)),
          ]),
          RangeSlider(values:range, min:0, max:500, divisions:50,
            activeColor:AppColors.primary, inactiveColor:AppColors.divider,
            onChanged:(r)=>setS(()=>range=r)),
          const SizedBox(height:20),
          PrimaryButton(text:'Apply Filters',onPressed:()=>Navigator.pop(context)),
          const SizedBox(height:8),
        ]))));
  }
}

class _ListCard extends StatelessWidget {
  final dynamic product; final VoidCallback onTap;
  const _ListCard({required this.product, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap:onTap,
    child: Container(margin: const EdgeInsets.only(bottom:12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color:AppColors.white,
        borderRadius:BorderRadius.circular(16),
        boxShadow:[BoxShadow(color:Colors.black.withOpacity(0.05),blurRadius:10,offset:const Offset(0,4))]),
      child: Row(children: [
        ClipRRect(borderRadius:BorderRadius.circular(12),
          child: Image.network(product.imageUrl,width:90,height:90,fit:BoxFit.cover,
              errorBuilder:(_,__,___)=>Container(width:90,height:90,color:AppColors.background,
                  child:const Icon(Icons.image_outlined,color:AppColors.textLight)))),
        const SizedBox(width:14),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(product.brand,style:GoogleFonts.jost(fontSize:11,fontWeight:FontWeight.w600,
              color:AppColors.accent,letterSpacing:1)),
          Text(product.name,style:GoogleFonts.cormorantGaramond(fontSize:16,
              fontWeight:FontWeight.w600,color:AppColors.textDark)),
          const SizedBox(height:6),
          RatingStars(rating:product.rating,reviewCount:product.reviewCount),
          const SizedBox(height:6),
          Row(children:[
            Text('\$${product.price.toStringAsFixed(2)}',style:GoogleFonts.jost(
                fontSize:15,fontWeight:FontWeight.w700,color:AppColors.primary)),
            if(product.hasDiscount)...[
              const SizedBox(width:8),
              Text('\$${product.originalPrice!.toStringAsFixed(2)}',style:GoogleFonts.jost(
                  fontSize:12,color:AppColors.textLight,decoration:TextDecoration.lineThrough)),
            ],
          ]),
        ])),
      ])));
}