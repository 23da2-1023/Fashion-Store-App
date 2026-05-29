import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../utils/app_theme.dart';
import '../utils/app_router.dart';
import '../widgets/shared_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  final List<String> _recent = ['Silk Blouse','Velvet Dress','Leather Bag','Cashmere Coat'];
  final List<String> _trending = ['Summer Dresses','Minimalist Sneakers','Gold Necklace','Oversized Jacket','Linen Tops'];

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final results = _query.isEmpty ? [] : products.products.where((p){
      final q=_query.toLowerCase();
      return p.name.toLowerCase().contains(q)||p.brand.toLowerCase().contains(q)||
          p.category.toLowerCase().contains(q)||p.tags.any((t)=>t.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.primary,
        title: Container(height:42,
          decoration:BoxDecoration(color:Colors.white.withOpacity(0.15),borderRadius:BorderRadius.circular(10)),
          child:TextField(controller:_ctrl,autofocus:true,
            onChanged:(v)=>setState(()=>_query=v),
            style:GoogleFonts.jost(color:Colors.white,fontSize:15),
            decoration:InputDecoration(
              hintText:'Search for styles...',
              hintStyle:GoogleFonts.jost(color:Colors.white60,fontSize:15),
              border:InputBorder.none,enabledBorder:InputBorder.none,focusedBorder:InputBorder.none,
              prefixIcon: const Icon(Icons.search_rounded,color:Colors.white70,size:20),
              suffixIcon:_query.isNotEmpty?GestureDetector(onTap:(){_ctrl.clear();setState(()=>_query='');},
                  child: const Icon(Icons.clear_rounded,color:Colors.white70,size:18)):null,
              contentPadding: const EdgeInsets.symmetric(vertical:10),
              filled:false))),
        actions:[TextButton(onPressed:()=>Navigator.pop(context),
            child:Text('Cancel',style:GoogleFonts.jost(color:AppColors.white,fontWeight:FontWeight.w500)))]),
      body: _query.isEmpty ? _buildEmpty() : results.isEmpty ? _buildNoResults() : _buildResults(results),
    );
  }

  Widget _buildEmpty() => ListView(padding: const EdgeInsets.all(20),children:[
    if (_recent.isNotEmpty)...[
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Text('Recent Searches',style:GoogleFonts.cormorantGaramond(fontSize:18,fontWeight:FontWeight.w700)),
        TextButton(onPressed:()=>setState(()=>_recent.clear()),
            child:Text('Clear',style:GoogleFonts.jost(fontSize:13,color:AppColors.accent))),
      ]),
      const SizedBox(height:10),
      Wrap(spacing:8,runSpacing:8,children:_recent.map((s)=>_Chip(
        label:s,icon:Icons.history_rounded,
        onTap:(){_ctrl.text=s;setState(()=>_query=s);})).toList()),
      const SizedBox(height:24),
    ],
    Text('Trending Now',style:GoogleFonts.cormorantGaramond(fontSize:18,fontWeight:FontWeight.w700)),
    const SizedBox(height:10),
    Wrap(spacing:8,runSpacing:8,children:_trending.map((s)=>_Chip(
      label:s,icon:Icons.trending_up_rounded,isTrend:true,
      onTap:(){_ctrl.text=s;setState(()=>_query=s);})).toList()),
    const SizedBox(height:24),
    Text('Categories',style:GoogleFonts.cormorantGaramond(fontSize:18,fontWeight:FontWeight.w700)),
    const SizedBox(height:12),
    GridView.count(shrinkWrap:true,physics: const NeverScrollableScrollPhysics(),
      crossAxisCount:3,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.2,
      children:context.read<ProductProvider>().categories.where((c)=>c!='All').map((cat)=>
        GestureDetector(onTap:(){
          context.read<ProductProvider>().setCategory(cat);
          Navigator.pushReplacementNamed(context,AppRouter.productListing,arguments:cat);
        },
        child:Container(decoration:BoxDecoration(color:AppColors.white,
            borderRadius:BorderRadius.circular(14),border:Border.all(color:AppColors.divider)),
          child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            const Icon(Icons.category_outlined,color:AppColors.primary,size:26),
            const SizedBox(height:6),
            Text(cat,style:GoogleFonts.jost(fontSize:11,fontWeight:FontWeight.w600,color:AppColors.textDark),
                textAlign:TextAlign.center),
          ])))).toList()),
  ]);

  Widget _buildNoResults() => Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
    const Icon(Icons.search_off_rounded,size:64,color:AppColors.textLight),
    const SizedBox(height:16),
    Text('No results for "$_query"',style:GoogleFonts.cormorantGaramond(
        fontSize:22,fontWeight:FontWeight.w700)),
    const SizedBox(height:8),
    Text('Try a different keyword',style:GoogleFonts.jost(fontSize:14,color:AppColors.textMedium)),
  ]));

  Widget _buildResults(List results) => Column(children:[
    Padding(padding: const EdgeInsets.fromLTRB(16,12,16,6),
      child:Text('${results.length} result${results.length!=1?'s':''} for "$_query"',
          style:GoogleFonts.jost(fontSize:13,color:AppColors.textMedium))),
    Expanded(child:GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:0.62),
      itemCount: results.length,
      itemBuilder:(_,i)=>ProductCard(
          product:results[i],
          heroTagSuffix: 'search',        // ← fix hero conflict
          onTap:()=>Navigator.pushNamed(context,AppRouter.productDetails,arguments:results[i])))),
  ]);
}

class _Chip extends StatelessWidget {
  final String label; final IconData icon;
  final bool isTrend; final VoidCallback onTap;
  const _Chip({required this.label,required this.icon,required this.onTap,this.isTrend=false});
  @override
  Widget build(BuildContext context)=>GestureDetector(onTap:onTap,
    child:Container(padding: const EdgeInsets.symmetric(horizontal:12,vertical:7),
      decoration:BoxDecoration(color:AppColors.white,borderRadius:BorderRadius.circular(20),
          border:Border.all(color:AppColors.divider)),
      child:Row(mainAxisSize:MainAxisSize.min,children:[
        Icon(icon,size:14,color:isTrend?AppColors.primary:AppColors.textLight),
        const SizedBox(width:6),
        Text(label,style:GoogleFonts.jost(fontSize:13,color:AppColors.textDark)),
      ])));
}